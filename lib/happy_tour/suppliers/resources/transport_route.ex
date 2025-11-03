defmodule HappyTour.Suppliers.TransportRoute do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  postgres do
    table "supplier_transport_routes"
    repo(HappyTour.Repo)

    references do
      reference(:transport, index?: true, on_delete: :delete)
    end
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Route: #{record.route}
         Description: #{record.description}
         Price: #{record.price}
        """
      end

      used_attributes [
        :route,
        :description,
        :price
      ]
    end

    strategy :ash_oban
    ash_oban_trigger_name :transport_route_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :transport_route_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :transport_route_vectorizer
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
      description "Create a new transport route with price"
      primary? true
      accept [:route, :description, :price]
    end

    update :update do
      description "Update an existing transport route with price"
      primary? true
      accept [:route, :description, :price]
      require_atomic? false
    end

    read :search_routes do
      description "List Transport routes, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only route companies with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(route, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :route, :string do
      description "The route of the transport route"
      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "A description of the transport route"
      allow_nil? false
      public? true
    end

    attribute :price, :integer do
      description "The price of the transport route"
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :transport, HappyTour.Suppliers.Transport do
      allow_nil? false
    end
  end

  aggregates do
  end
end
