defmodule HappyTour.Operations.Trip do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Operations,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "tour_trips"
    repo(HappyTour.Repo)
  end

  attributes do
    uuid_primary_key :id

    attribute :description, :string do
      allow_nil? false
    end

    attribute :number_of_guests, :integer do
      allow_nil? false
    end

    attribute :start_date, :utc_datetime do
      allow_nil? false
    end

    attribute :end_date, :utc_datetime do
      allow_nil? false
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  aggregates do
  end
end
