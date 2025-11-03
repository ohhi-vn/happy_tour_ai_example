defmodule HappyTour.Operations do
  use Ash.Domain, otp_app: :happy_tour, extensions: [AshPhoenix]

  resources do
    resource HappyTour.Operations.Trip do
    end

    resource HappyTour.Operations.ProcessingState do
    end

    resource HappyTour.Operations.Item do
    end
  end
end
