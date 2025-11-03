defmodule HappyTour.AiAgents.Hotel do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    data_layer: :embedded,
    extensions: [AshAi]

  actions do
    action :extract_info, HappyTour.AiAgents.Types.HotelInfo do
      description """
      Scans a given content for hotel information,
      extracting their name, location, rank (number of stars),

      calculate how many nights are required.
      number of nights is calculated based on the duration of the tour example: 3 days of tour has 2 nights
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
