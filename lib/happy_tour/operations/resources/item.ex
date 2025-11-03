defmodule HappyTour.Operations.Item do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Operations,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "tour_items"
    repo(HappyTour.Repo)
  end

  attributes do
    uuid_primary_key :id

    attribute :type, :string do
      allow_nil? false
    end

    attribute :amount, :integer do
      allow_nil? false
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :hotel, HappyTour.Operations.Trip do
      allow_nil? false
    end
  end

  aggregates do
  end
end
