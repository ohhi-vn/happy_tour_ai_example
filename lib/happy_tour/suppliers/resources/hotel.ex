defmodule HappyTour.Suppliers.Hotel do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  use Namespace, Suppliers

  postgres do
    table "supplier_hotels"
    repo(HappyTour.Repo)
  end

  tools do
    # Returns only public attributes
    tool :read_hotel, Hotel, :read

    # Returns public attributes AND loaded relationships/calculations
    # Note: loaded fields can include private attributes
    tool :read_hotel_with_details, Hotel, :read, load: [:hotel_rooms]
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Name: #{record.name}
         Location: #{record.location}
         Stars(rank): #{record.rank}
        """
      end

      used_attributes [:name, :location, :rank]
    end

    strategy :ash_oban
    ash_oban_trigger_name :hotel_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :hotel_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :hotel_vectorizer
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
      description "Create a new hotel with details about rank(star), where(location), and room type with price"

      accept [:name, :rank, :location]
      argument :hotel_rooms, {:array, :map}

      change manage_relationship(:hotel_rooms, type: :direct_control)
    end

    read :search do
      description "List Hotels, optionally filtering by name."

      argument :query, :ci_string do
        description "Return only hotels with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(name, ^arg(:query)))

      pagination offset?: true, default_limit: 20
    end

    update :update do
      accept [:name, :rank, :location]
      argument :hotel_rooms, {:array, :map}

      require_atomic? false

      change manage_relationship(:hotel_rooms, type: :direct_control)
    end

    read :search_by_location do
      description "List Hotels, optionally filtering by location."

      argument :query, :ci_string do
        description "Return only hotels with names including the given value."
        constraints allow_empty?: true
        default ""
      end

      filter expr(contains(location, ^arg(:query)))

      prepare build(load: [:hotel_rooms])

      pagination offset?: true, default_limit: 12
    end

    read :search_by_rank do
      description "List Hotels, optionally filtering by rank."

      argument :query, :integer do
        description "Return only hotels with names including the given value."
      end

      filter expr(expr(rank == ^arg(:query)))

      prepare build(load: [:hotel_rooms])

      pagination offset?: true, default_limit: 12
    end

    action :calculate_price do
      description "Calculate the price of a hotel based on its rank and location."

      argument :hotel_id, :uuid do
        description "The ID of the hotel"
        allow_nil? false
      end

      argument :number_rooms, :integer do
        description "The number of rooms in the hotel"
      end

      argument :room_type, :string do
        description "The type of room"
      end
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      description "The name of the hotel"

      allow_nil? false
      public? true
      constraints min_length: 3, max_length: 1000
    end

    attribute :rank, :integer do
      description "The rank(stars) of the hotel"

      allow_nil? false
      public? true

      constraints min: 1, max: 5
    end

    attribute :location, :string do
      description "The location/address of the hotel"

      public? true
      constraints min_length: 3, max_length: 2000
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    has_many :hotel_rooms, HotelRoom do
      description "The rooms details of the hotel"

      sort price_per_room: :asc
    end
  end

  aggregates do
    sum :total_rooms, HotelRoom, :number_of_rooms
  end

  identities do
    identity :unique_hotel_name_location, [:name, :location],
      message: "already exists for this hotel"
  end
end
