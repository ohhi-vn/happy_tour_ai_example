defmodule HappyTour.TourRoutes.Location do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.TourRoutes,
    data_layer: AshPostgres.DataLayer

  use Namespace, TourRoutes

  postgres do
    table "tour_locations"
    repo(HappyTour.Repo)
  end

  actions do
    defaults [:read, :destroy, :update]

    create :create do
      primary? true

      description "Create a new location"
      accept [:name, :description]
    end

    read :search do
      description "List all locations, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only locations with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 20
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "The name of the location"

      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "The description of the location for tour.
      what are interesting about it"

      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    # has_many :attractions, Attraction
  end

  aggregates do
  end

  identities do
    identity :unique_name_location, [:name], message: "already exists for this location"
  end
end
