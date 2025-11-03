defmodule HappyTour.TourRoutes.Attraction do
  alias AshJsonApi.Domain.JsonApi.Routes.BaseRoute.Route

  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.TourRoutes,
    data_layer: AshPostgres.DataLayer

  use Namespace, TourRoutes

  postgres do
    table "tour_routes_attractions"
    repo(HappyTour.Repo)
  end

  actions do
    defaults [:read, :destroy, :update]

    read :read_by_name do
      description "Read an attraction by name"
      argument :name, :string

      filter(expr(name == ^arg(:name)))
    end

    create :create do
      primary? true

      description "Create a new attraction"
      accept [:name, :description, :location, :price]
    end

    read :search do
      description "List all attractions, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only attractions with names including the given value."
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
      description "The name of the attraction"

      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "The description of the attraction like other names
      what are interesting about it"

      allow_nil? false
      public? true
    end

    attribute :location, :string do
      description "The location of the attraction"

      public? true
    end

    attribute :price, :integer do
      description "The price per person of the attraction"
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    many_to_many :routes, Route do
      through RouteAttraction
      source_attribute_on_join_resource :attraction_id
      destination_attribute_on_join_resource :route_id
    end

    has_many :route_attractions, RouteAttraction do
      destination_attribute :attraction_id
    end
  end

  aggregates do
  end

  identities do
    identity :unique_name_location, [:name, :location],
      message: "already exists for this attraction"
  end
end
