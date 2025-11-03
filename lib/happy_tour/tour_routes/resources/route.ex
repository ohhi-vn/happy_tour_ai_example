defmodule HappyTour.TourRoutes.Route do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.TourRoutes,
    data_layer: AshPostgres.DataLayer

  use Namespace, TourRoutes

  postgres do
    table "tour_routes_routes"
    repo(HappyTour.Repo)
  end

  actions do
    defaults [:read, :update, :destroy]

    create :create do
      description "Create a new tour route"
      accept [:name, :description, :location]

      argument :route_attractions, {:array, :map}

      change manage_relationship(:route_attractions, type: :direct_control)
    end

    read :search do
      description "List all routes, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only routes with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 20
    end

    update :update_attractions do
      argument :route_attractions, {:array, :map}
      change manage_relationship(:route_attractions, type: :direct_control)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "The name of the tour route"

      allow_nil? false
      public? true
    end

    attribute :location, :string do
      description "The location of the tour route"

      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "The description of the tour route like other names
      what are interesting about it"

      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    many_to_many :attractions, Attraction do
      through RouteAttraction
      source_attribute_on_join_resource :route_id
      destination_attribute_on_join_resource :attraction_id
    end

    has_many :route_attractions, RouteAttraction do
      destination_attribute :attraction_id
    end
  end

  aggregates do
  end

  identities do
    identity :unique_name_location, [:name, :location],
      message: "already exists for this route in location"
  end
end
