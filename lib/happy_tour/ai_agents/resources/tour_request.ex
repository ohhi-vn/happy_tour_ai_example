defmodule HappyTour.AiAgents.TourRequest do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    data_layer: :embedded,
    extensions: [AshAi]

  actions do
    defaults [:read, :destroy]

    create :create do
      description "Create a new hotel with details about rank(star), where(location), and room type with price"

      accept [:title, :requirement]

      change manage_relationship(:hotel_rooms, type: :direct_control)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :title, :string do
      description "The name of the hotel"

      allow_nil? false
      public? true
      constraints min_length: 3, max_length: 1000
    end

    attribute :requirement, :string do
      description "The name of the hotel"

      allow_nil? false
      public? true
      constraints min_length: 100, max_length: 10_000
    end

    attribute :status, :atom do
      allow_nil? false
      constraints one_of: [:pending, :extracting, :extracted, :estimating, :estimated, :done]
      default :pending
    end
  end
end
