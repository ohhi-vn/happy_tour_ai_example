defmodule HappyTour.Chat do
  use Ash.Domain, otp_app: :happy_tour, extensions: [AshPhoenix]

  resources do
    resource HappyTour.Chat.Conversation do
      define :create_conversation, action: :create
      define :get_conversation, action: :read, get_by: [:id]
      define :list_conversations, action: :read
      define :update_conversation_name, action: :generate_name
    end

    resource HappyTour.Chat.Message do
      define :message_history,
        action: :for_conversation,
        args: [:conversation_id],
        default_options: [query: [sort: [inserted_at: :desc]]]

      define :create_message, action: :create
    end
  end
end
