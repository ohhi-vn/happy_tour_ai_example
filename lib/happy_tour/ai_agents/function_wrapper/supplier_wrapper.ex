defmodule HappyTour.AiAgents.FunctionWrapper.SupplierWrapper do
  @moduledoc """
  Wrapper module for supplier functions.
  """

  alias LangChain.Function

  use Namespace, Suppliers

  def tools do
    [
      Function.new!(%{
        name: "search_hotels",
        description: "Return JSON object of the hotel information.",
        parameters_schema: %{
          type: "object",
          properties: %{
            location: %{type: "string", description: "The location of the hotel."}
          },
          required: ["location"]
        },
        function: fn %{"location" => location} = _args, _context ->
          # This uses the user_id provided through the context to call our Elixir function.
          {:ok, Jason.encode!(Suppliers.search_hotels_by_location(location))}
        end
      }),
      Function.new!(%{
        name: "search_transports",
        description: "Return JSON object of the transport information.",
        parameters_schema: %{
          type: "object",
          properties: %{
            location: %{type: "string", description: "The location of the transport."}
          },
          required: ["location"]
        },
        function: fn %{"location" => location} = _args, _context ->
          # This uses the user_id provided through the context to call our Elixir function.
          {:ok, Jason.encode!(Suppliers.search_transports_by_location(location))}
        end
      })
    ]
  end
end
