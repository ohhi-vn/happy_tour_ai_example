defmodule HappyTourWeb.Transport.FormLive do
  use HappyTourWeb, :live_view

  alias HappyTour.Suppliers

  require Logger

  def mount(%{"id" => transport_id}, _session, socket) do
    transport = Suppliers.get_transport_by_id!(transport_id, load: [:transport_routes])

    form =
      Suppliers.form_to_update_transport(transport)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Transport")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      Suppliers.form_to_create_transport()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Transport")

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
      {:ok, transport} ->
        socket =
          socket
          |> put_flash(:info, "Transport #{transport.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save transport data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save transport data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end

  def handle_event("add-route", _params, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.add_form(form, :transport_routes)
      end)

    {:noreply, socket}
  end

  def handle_event("remove-route", %{"path" => path}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.remove_form(form, path)
      end)

    {:noreply, socket}
  end

  def handle_event("reorder-routes", %{"order" => order}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.sort_forms(form, [:transport_routes], order)
      end)

    {:noreply, socket}
  end

  def route_inputs(assigns) do
    ~H"""
    <.h2>Routes</.h2>

    <table class="w-full">
      <thead class="border-b border-zinc-100">
        <tr>
          <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Route</th>
          <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Description</th>
          <th class="text-left font-medium text-sm pb-1 px-3">Price</th>
        </tr>
      </thead>
      <tbody phx-hook="routeSort" id="routeSort">
        <.inputs_for :let={route_form} field={@form[:transport_routes]}>
          <tr>
            <td class="px-3" colspan="2">
              <label for={route_form[:route].id} class="hidden">Route</label>
              <.input field={route_form[:route]} />
            </td>
            <td class="px-3" colspan="2">
              <label for={route_form[:description].id} class="hidden">Description</label>
              <.input field={route_form[:description]} />
            </td>
            <td class="px-3">
              <label for={route_form[:price].id} class="hidden">Price</label>
              <.input field={route_form[:price]} />
            </td>

            <td class="w-12">
              <.button_link
                phx-click="remove-route"
                phx-value-path={route_form.name}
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

    <.button_link phx-click="add-route" kind="primary" size="sm" inverse>
      Add Route
    </.button_link>
    """
  end
end
