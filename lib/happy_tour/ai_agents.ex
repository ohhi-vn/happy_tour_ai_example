defmodule HappyTour.AiAgents do
  use Ash.Domain, otp_app: :happy_tour, extensions: [AshAi, AshPhoenix]

  require Logger

  alias __MODULE__

  tools do
    tool :ai_agent_convert_to_usd, AiAgents.Currencies, :convert_to_usd
    tool :ai_agent_convert_to_vnd, AiAgents.Currencies, :convert_to_vnd
    tool :ai_agent_extract_hotel, AiAgents.Hotel, :extract_hotel
    tool :ai_agent_extract_transport, AiAgents.Transport, :extract_transport
    tool :ai_agent_extract_attraction, AiAgents.Attraction, :extract_attraction
    tool :ai_agent_extract_tour_guide, AiAgents.TourGuide, :extract_tour_guide
  end

  forms do
    form :create_tour_request
  end

  resources do
    resource HappyTour.AiAgents.Attraction do
      define :extract_attraction, action: :extract_info_attraction, args: [:content]
    end

    resource HappyTour.AiAgents.Currencies do
      define :convert_to_usd, action: :convert_to_usd, args: [:to_convert]
      define :convert_to_vnd, action: :convert_to_vnd, args: [:to_convert]
    end

    resource HappyTour.AiAgents.Hotel do
      define :extract_hotel, action: :extract_info, args: [:content]
    end

    resource HappyTour.AiAgents.Transport do
      define :extract_transport, action: :extract_info, args: [:content]
    end

    resource HappyTour.AiAgents.TourRequest do
      define :create_tour_request, action: :create, args: [:content]
    end

    resource HappyTour.AiAgents.TourGuide do
      define :extract_tour_guide, action: :extract_info, args: [:content]
    end
  end

  def extract_all_info(tour_requirements) do
    with {:ok, hotel} <- extract_hotel(tour_requirements),
         {:ok, transport} <- extract_transport(tour_requirements),
         {:ok, tour_guide} <- extract_tour_guide(tour_requirements),
         {:ok, attraction} <- extract_attraction(tour_requirements) do
      {:ok,
       %{
         hotel: hotel,
         transport: transport,
         tour_guide: tour_guide,
         attraction: attraction
       }}
    else
      incorrected_result ->
        Logger.warning(
          "Failed to extract all information, result: #{inspect(incorrected_result)}"
        )

        {:error, "Failed to extract all information"}
    end
  end
end
