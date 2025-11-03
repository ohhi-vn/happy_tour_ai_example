defmodule HappyTour.Chat.Conversation do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.Chat,
    extensions: [AshOban],
    data_layer: AshPostgres.DataLayer,
    notifiers: [Ash.Notifier.PubSub]

  oban do
    triggers do
      trigger :name_conversation do
        action :generate_name
        queue :conversations
        lock_for_update? false
        worker_module_name HappyTour.Chat.Message.Workers.NameConversation
        scheduler_module_name HappyTour.Chat.Message.Schedulers.NameConversation
        where expr(needs_title)
      end
    end
  end

  postgres do
    table "conversations"
    repo(HappyTour.Repo)
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      accept [:title]
    end

    update :generate_name do
      accept []
      transaction? false
      require_atomic? false
      change HappyTour.Chat.Conversation.Changes.GenerateName
    end
  end

  pub_sub do
    module HappyTourWeb.Endpoint
    prefix "chat"
  end

  attributes do
    uuid_v7_primary_key :id

    attribute :title, :string do
      public? true
    end

    timestamps()
  end

  relationships do
    has_many :messages, HappyTour.Chat.Message do
      public? true
    end
  end

  calculations do
    calculate :needs_title, :boolean do
      calculation expr(
                    is_nil(title) and
                      (count(messages) > 3 or
                         (count(messages) > 1 and inserted_at < ago(10, :minute)))
                  )
    end
  end
end
