defmodule HappyTour.AiAgents.Transport do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    data_layer: :embedded,
    extensions: [AshAi]

  actions do
    action :extract_info, HappyTour.AiAgents.Types.TransportInfo do
      description """
      Scans a given content for transport information, extracting their route.
      route name like "hanoi - airport", "hanoi - city", "hanoi - halong", "hanoi - haiphong"

      calculate how many seats are needed for transport.
      """

      argument :content, :string do
        allow_nil? false
        description "content of tour requirements"
      end

      run prompt(
            HappyTour.LlmModel.get_chat_model(),
            tools: []
          )
    end
  end
end
