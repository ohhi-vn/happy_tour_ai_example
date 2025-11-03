defmodule HappyTour.Suppliers.Transport do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  use Namespace, Suppliers

  postgres do
    table "supplier_transports"
    repo(HappyTour.Repo)
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Name: #{record.name}
         Location: #{record.location}
         Number of Seats: #{record.number_of_seats}
        """
      end

      used_attributes [
        :name,
        :number_of_seats,
        :location
      ]
    end

    strategy :ash_oban
    ash_oban_trigger_name :transport_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :transport_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :transport_vectorizer
        worker_read_action :read
        worker_module_name __MODULE__.AshOban.Worker.UpdateEmbeddings
        scheduler_module_name __MODULE__.AshOban.Scheduler.UpdateEmbeddings

        # change this to a cron expression if you want to rerun the embedding at specified intervals
        scheduler_cron false
      end
    end
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      description "create new transport car with name, number of seats, location and transport routes"
      accept [:name, :number_of_seats, :location]
      argument :transport_routes, {:array, :map}

      change manage_relationship(:transport_routes, type: :direct_control)
    end

    read :search do
      description "List Transport company, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only transport companies with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    read :search_by_location do
      description "List Transport company, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only transport companies with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(location, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    update :update do
      accept [:name, :number_of_seats, :location]
      argument :transport_routes, {:array, :map}

      require_atomic? false

      change manage_relationship(:transport_routes, type: :direct_control)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "name of the transport car"
      allow_nil? false
      public? true
    end

    attribute :number_of_seats, :integer do
      description "number of seats in the transport car"
      allow_nil? false
      public? true
    end

    attribute :location, :string do
      description "location working of the transport car"
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    has_many :transport_routes, TransportRoute do
      description "a route of the transport car"
      sort price: :asc
    end
  end

  aggregates do
  end

  identities do
    identity :unique_transport_name_location, [:name, :location],
      message: "already exists for this transport"
  end
end
