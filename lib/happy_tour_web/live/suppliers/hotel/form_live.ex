defmodule HappyTourWeb.Hotel.FormLive do
  use HappyTourWeb, :live_view

  use Namespace, Suppliers

  require Logger

  def mount(%{"id" => hotel_id}, _session, socket) do
    hotel = Suppliers.get_hotel_by_id!(hotel_id, load: [:hotel_rooms])

    form =
      Suppliers.form_to_update_hotel(hotel)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Hotel")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      Suppliers.form_to_create_hotel()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Hotel")

    {:ok, socket}
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, hotel} ->
        socket =
          socket
          |> put_flash(:info, "Hotel #{hotel.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save hotel data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save hotel data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end

  def handle_event("add-room", _params, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.add_form(form, :hotel_rooms)
      end)

    {:noreply, socket}
  end

  def handle_event("remove-room", %{"path" => path}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.remove_form(form, path)
      end)

    {:noreply, socket}
  end

  def handle_event("reorder-rooms", %{"order" => order}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.sort_forms(form, [:hotel_rooms], order)
      end)

    {:noreply, socket}
  end

  def room_inputs(assigns) do
    ~H"""
    <.h2>Rooms</.h2>

    <table class="w-full">
      <thead class="border-b border-zinc-100">
        <tr>
        <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Room Type</th>
          <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Description</th>
          <th class="text-left font-medium text-sm pb-1 px-3">Beds per room</th>
          <th class="text-left font-medium text-sm pb-1 px-3">Number of rooms</th>
          <th class="text-left font-medium text-sm pb-1 px-3">Price per room</th>
        </tr>
      </thead>
      <tbody phx-hook="roomSort" id="roomSort">
        <.inputs_for :let={room_form} field={@form[:hotel_rooms]}>
          <tr>
          <td class="px-3" colspan="2">
            <label for={room_form[:room_type].id} class="hidden">Room Type</label>
            <.input field={room_form[:room_type]} type="text" />
          </td>
            <td class="px-3" colspan="2">
              <label for={room_form[:description].id} class="hidden">Description</label>
              <.input field={room_form[:description]} type="text" />
            </td>
            <td class="px-3">
              <label for={room_form[:beds_per_room].id} class="hidden">Beds per room</label>
              <.input field={room_form[:beds_per_room]} type="number"/>
            </td>
            <td class="px-3">
              <label for={room_form[:number_of_rooms].id} class="hidden">Number of rooms</label>
              <.input field={room_form[:number_of_rooms]} type="number"  />
            </td>
            <td class="px-3">
              <label for={room_form[:price_per_room].id} class="hidden">Price per room</label>
              <.input field={room_form[:price_per_room]} />
            </td>


            <td class="w-12">
              <.button_link
                phx-click="remove-room"
                phx-value-path={room_form.name}
                kind="error"
                size="xs"
                inverse
              >
                <span class="hidden">Delete</span>
                <.icon name="hero-trash" class="size-5" />
              </.button_link>
            </td>
          </tr>
        </.inputs_for>
      </tbody>
    </table>

    <.button_link phx-click="add-room" kind="primary" size="sm" inverse>
      Add Room
    </.button_link>
    """
  end
end
