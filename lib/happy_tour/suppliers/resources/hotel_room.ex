defmodule HappyTour.Suppliers.HotelRoom do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Suppliers,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshAi, AshOban]

  postgres do
    table "supplier_hotel_rooms"
    repo(HappyTour.Repo)

    references do
      reference(:hotel, index?: true, on_delete: :delete)
    end
  end

  vectorize do
    full_text do
      text fn record ->
        """
         Room Type: #{record.room_type}
         Description: #{record.description}
         price per room: #{record.price_per_room}
         Number of beds per room: #{record.beds_per_room}
         number_of_rooms: #{record.number_of_rooms}
        """
      end

      used_attributes [
        :room_type,
        :price_per_room,
        :description,
        :beds_per_room,
        :number_of_rooms
      ]
    end

    strategy :ash_oban
    ash_oban_trigger_name :hotel_room_vectorize_trigger

    # See the section below on defining an embedding model
    embedding_model HappyTour.GoogleAiEmbeddingModel
  end

  oban do
    triggers do
      trigger :hotel_room_vectorize_trigger do
        action :ash_ai_update_embeddings
        queue :hotel_room_vectorizer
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
      description "Create type of room in hotel and price per night, number of beds, number of rooms, price"
      primary? true

      accept [
        :room_type,
        :price_per_room,
        :description,
        :beds_per_room,
        :number_of_rooms
      ]
    end

    update :update do
      description "Update type of room in hotel and price per night, number of beds, number of rooms, price"
      primary? true

      accept [
        :price_per_room,
        :room_type,
        :description,
        :beds_per_room,
        :number_of_rooms
      ]

      require_atomic? false
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :room_type, :string do
      description "the room type"
      allow_nil? false
      public? true
    end

    attribute :description, :string do
      description "Description of the room type"
      allow_nil? false
      public? true
    end

    attribute :price_per_room, :integer do
      description "Price per night for the room type"
      allow_nil? false
      public? true
    end

    attribute :beds_per_room, :integer do
      description "Number of beds in the room type"
      allow_nil? false
      public? true
    end

    attribute :number_of_rooms, :integer do
      description "Number of rooms of this type"
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :hotel, HappyTour.Suppliers.Hotel do
      description "Hotel where the room type is available"
      allow_nil? false
    end
  end

  aggregates do
  end
end
