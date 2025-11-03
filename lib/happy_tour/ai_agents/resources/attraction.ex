defmodule HappyTour.AiAgents.Attraction do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    data_layer: :embedded,
    extensions: [AshAi]

  actions do
    action :extract_info_attraction, {:array, HappyTour.AiAgents.Types.AttractionInfo} do
      description """
      Scan a tour requirement for get attractions location tourists want to visit.

      Just get name of attractions and its location tourists want to visit.
      """

      argument :content, :string do
        allow_nil? false
        description "content of attraction place, including its details, ticket price"
      end

      run prompt(
            HappyTour.LlmModel.get_chat_model(),
            tools: []
          )
    end
  end
end
