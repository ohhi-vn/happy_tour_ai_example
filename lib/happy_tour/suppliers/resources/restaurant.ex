defmodule HappyTour.Suppliers.Restaurant do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  postgres do
    table "supplier_restaurants"
    repo(HappyTour.Repo)
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Name: #{record.name}
         Location: #{record.location}
         Average Price: #{record.average_price}
         Seats: #{record.seats}
        """
      end

      used_attributes [:name, :average_price, :location, :seats]
    end

    strategy :ash_oban
    ash_oban_trigger_name :restaurant_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :restaurant_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :restaurant_vectorizer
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
      description "Create a new restaurant with price, location, seats, price"
      accept [:name, :average_price, :location, :seats]
    end

    read :search do
      description "List Restaurants, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only restaurants with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    read :search_by_location do
      description """
      List Restaurants, optionally filtering by location. example: "Hanoi"
      """

      argument :query, :ci_string do
        description "Return only restaurants with locations including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(location, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    update :update do
      accept [:name, :average_price, :location, :seats]
      require_atomic? false
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "name of the restaurant"
      allow_nil? false
      public? true
    end

    attribute :average_price, :integer do
      description "average price per person of the restaurant"

      allow_nil? false
    end

    attribute :location, :string do
      description "location of the restaurant"

      allow_nil? false
      public? true
    end

    attribute :seats, :integer do
      description "number of seats available at the restaurant"

      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
  end

  aggregates do
  end

  identities do
    identity :unique_restaurant_name_location, [:name, :location],
      message: "already exists for this restaurant"
  end
end
