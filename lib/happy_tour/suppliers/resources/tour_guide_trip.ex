defmodule HappyTour.Suppliers.TourGuideTrip do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  postgres do
    table "supplier_tour_guide_trips"
    repo(HappyTour.Repo)

    references do
      reference(:tour_guide, index?: true, on_delete: :delete)
    end
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Trip: #{record.trip}
         Description: #{record.description}
         Price: #{record.price}
        """
      end

      used_attributes [
        :trip,
        :description,
        :price
      ]
    end

    strategy :ash_oban
    ash_oban_trigger_name :tour_guide_trip_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :tour_guide_trip_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :tour_guide_trip_vectorizer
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
      description "Create a new tour guide trip with person information and trips pricing details"
      primary? true
      accept [:trip, :description, :price]
    end

    update :update do
      description "Update an existing tour guide trip with person information and trips pricing details"
      primary? true
      accept [:trip, :description, :price]
      require_atomic? false
    end

    read :search do
      description "List tour guide trips, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only tour guide trips with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(trip, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :trip, :string do
      description "The trip of tour guide"
      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "A description of the transport route"
      allow_nil? false
      public? true
    end

    attribute :price, :integer do
      description "The price of the trip"
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :tour_guide, HappyTour.Suppliers.TourGuide do
      description "The tour guide associated with the trip"
      allow_nil? false
    end
  end

  aggregates do
  end
end
