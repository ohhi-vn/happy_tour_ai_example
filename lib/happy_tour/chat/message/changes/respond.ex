defmodule HappyTour.Chat.Message.Changes.Respond do
  use Ash.Resource.Change
  require Ash.Query

  alias LangChain.Chains.LLMChain
  alias LangChain.ChatModels.ChatOpenAI

  require Logger

  @impl true
  def change(changeset, _opts, context) do
    Ash.Changeset.before_transaction(changeset, fn changeset ->
      message = changeset.data

      messages =
        HappyTour.Chat.Message
        |> Ash.Query.filter(conversation_id == ^message.conversation_id)
        |> Ash.Query.filter(id != ^message.id)
        |> Ash.Query.select([:text, :source, :tool_calls, :tool_results])
        |> Ash.Query.sort(inserted_at: :asc)
        |> Ash.read!()
        |> Enum.filter(fn %{text: text} ->
          text != nil and String.trim(text) != ""
        end)
        |> Enum.concat([%{source: :user, text: String.trim(message.text)}])

      system_prompt =
        LangChain.Message.new_system!("""
        You are a helpful chat bot.
        Your job is to use the tools at your disposal to assist the user create a tour.
        Help user select destination from tools provided.
        Help user estimate the cost of the tour based on the destination and activities using tools.
        Data get from tools provided only.
        """)

      # add the names of tools you want available in your conversation here.
      # i.e tools: [:read_location]

      tools = [
        # Tour Routes
        :list_locations,
        :read_location,
        :search_attractions_by_location,
        ## Suppliers
        # Hotel
        :suppliers_search_hotels,
        :suppliers_search_hotels_by_location,
        :suppliers_search_hotels_by_rank,
        :suppliers_get_hotel,
        # # Transport
        :suppliers_search_transports,
        :suppliers_search_transports_by_location,
        :suppliers_get_transport,
        :suppliers_search_transport_routes,
        :suppliers_get_transport_route,
        # # Tour Guide
        :suppliers_search_tour_guides,
        :suppliers_search_tour_guides_by_location,
        :suppliers_search_tour_trip,
        :suppliers_get_tour_guide,
        # # Restaurant
        :suppliers_search_restaurants_by_location,
        :suppliers_search_restaurants,
        :suppliers_get_restaurant,
        # AI Extract data
        :ai_agent_extract_hotel,
        :ai_agent_extract_restaurant,
        :ai_agent_extract_transport,
        :ai_agent_extract_tour_guide,
        :ai_agent_convert_to_usd,
        :ai_agent_convert_to_vnd
      ]

      Logger.debug("LLM Tools: #{inspect(tools)}")

      message_chain = message_chain(messages)

      new_message_id = Ash.UUID.generate()

      %{
        llm: HappyTour.LlmModel.get_chat_model(),
        custom_context: Map.new(Ash.Context.to_opts(context))
      }
      |> LLMChain.new!()
      |> LLMChain.add_message(system_prompt)
      |> LLMChain.add_messages(message_chain)
      |> AshAi.setup_ash_ai(
        otp_app: :happy_tour,
        tools: tools,
        on_tool_start: fn %AshAi.ToolStartEvent{} = event ->
          # event includes: tool_name, action, resource, arguments, actor, tenant
          Logger.debug("LLM tool call starting #{event.tool_name}...")
        end,
        on_tool_end: fn %AshAi.ToolEndEvent{} = event ->
          # event includes: tool_name, result ({:ok, ...} or {:error, ...})
          Logger.debug(
            "LLM tool call completed #{event.tool_name}, result: #{inspect(event.result)}"
          )
        end
      )
      |> LLMChain.add_callback(%{
        on_llm_new_delta: fn _chain, deltas ->
          Logger.debug("New delta received, #{inspect(deltas)}")

          deltas
          |> List.wrap()
          |> Enum.each(fn delta ->
            content = LangChain.MessageDelta.content_to_string(delta)

            if not is_nil(content) and content != "" do
              HappyTour.Chat.Message
              |> Ash.Changeset.for_create(
                :upsert_response,
                %{
                  id: new_message_id,
                  response_to_id: message.id,
                  conversation_id: message.conversation_id,
                  text: content
                },
                actor: %AshAi{}
              )
              |> Ash.create!()
            end
          end)
        end,
        on_message_processed: fn _chain, data ->
          if (data.tool_calls && Enum.any?(data.tool_calls)) ||
               (data.tool_results && Enum.any?(data.tool_results)) ||
               LangChain.Message.ContentPart.content_to_string(data.content) not in [nil, ""] do
            HappyTour.Chat.Message
            |> Ash.Changeset.for_create(
              :upsert_response,
              %{
                id: new_message_id,
                response_to_id: message.id,
                conversation_id: message.conversation_id,
                complete: true,
                tool_calls:
                  data.tool_calls &&
                    Enum.map(
                      data.tool_calls,
                      &Map.take(&1, [:status, :type, :call_id, :name, :arguments, :index])
                    ),
                tool_results:
                  data.tool_results &&
                    Enum.map(
                      data.tool_results,
                      &Map.update(
                        Map.take(&1, [
                          :type,
                          :tool_call_id,
                          :name,
                          :content,
                          :display_text,
                          :is_error,
                          :options
                        ]),
                        :content,
                        nil,
                        fn content ->
                          LangChain.Message.ContentPart.content_to_string(content)
                        end
                      )
                    ),
                text: LangChain.Message.ContentPart.content_to_string(data.content) || ""
              },
              actor: %AshAi{}
            )
            |> Ash.create!()
          end
        end
      })
      |> LLMChain.run(mode: :while_needs_response)

      changeset
    end)
  end

  defp message_chain(messages) do
    Enum.flat_map(messages, fn
      %{source: :agent} = message ->
        langchain_message =
          LangChain.Message.new_assistant!(%{
            content: message.text,
            tool_calls:
              message.tool_calls &&
                Enum.map(
                  message.tool_calls,
                  &LangChain.Message.ToolCall.new!(
                    Map.take(&1, ["status", "type", "call_id", "name", "arguments", "index"])
                  )
                )
          })

        if message.tool_results && !Enum.empty?(message.tool_results) do
          [
            langchain_message,
            LangChain.Message.new_tool_result!(%{
              tool_results:
                Enum.map(
                  message.tool_results,
                  &LangChain.Message.ToolResult.new!(
                    Map.take(&1, [
                      "type",
                      "tool_call_id",
                      "name",
                      "content",
                      "display_text",
                      "is_error",
                      "options"
                    ])
                  )
                )
            })
          ]
        else
          [langchain_message]
        end

      %{source: :user, text: text} ->
        [LangChain.Message.new_user!(text)]
    end)
  end
end
