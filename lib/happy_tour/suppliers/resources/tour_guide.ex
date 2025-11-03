defmodule HappyTour.Suppliers.TourGuide do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  use Namespace, Suppliers

  postgres do
    table "supplier_tour_guides"
    repo(HappyTour.Repo)
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Name: #{record.name}
         Location: #{record.location}
         phone_number: #{record.phone_number}
         email: #{record.email}
        """
      end

      used_attributes [
        :name,
        :email,
        :phone_number,
        :location
      ]
    end

    strategy :ash_oban
    ash_oban_trigger_name :tour_guide_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :tour_guide_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :tour_guide_vectorizer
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
      description "Create a new tour guide with person information and trips pricing details"

      accept [
        :name,
        :email,
        :phone_number,
        :location
      ]

      argument :trips, {:array, :map}

      change manage_relationship(:trips, type: :direct_control)
    end

    read :search do
      description "List tour guides, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only tour guides with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    read :search_by_location do
      description "List tour guides, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only tour guides with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(location, ^arg(:query)))

      pagination offset?: true, default_limit: 12
    end

    update :update do
      description "Update tour guide information, includes trips and its price, valid date"

      accept [
        :name,
        :email,
        :phone_number,
        :location
      ]

      argument :trips, {:array, :map}

      require_atomic? false

      change manage_relationship(:trips, type: :direct_control)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "name of tour guide"
      allow_nil? false
      public? true
    end

    attribute :email, :string do
      description "email of tour guide"
      allow_nil? false
    end

    attribute :phone_number, :string do
      description "phone number of tour guide"
      allow_nil? false
    end

    attribute :location, :string do
      description "location work of tour guide"
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    has_many :trips, TourGuideTrip do
      description "a trip of the tour guide"
      sort price: :asc
    end
  end

  aggregates do
  end

  identities do
    identity :unique_guide_email, [:email], message: "email is already exists for this guide"

    identity :unique_guide_phone, [:phone_number],
      message: "phone number is already exists for this guide"
  end
end
