defmodule HappyTour.AiAgents.TourGuide do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    data_layer: :embedded,
    extensions: [AshAi]

  actions do
    action :extract_info, HappyTour.AiAgents.Types.TourGuideInfo do
      description """
      Scans a given content for calculation how many days are required for tour guide need to work,
      extracting their name, location, number of days.

      location is main location of tour.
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
