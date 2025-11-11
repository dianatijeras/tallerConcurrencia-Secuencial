defmodule NodoCliente do
  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_notificaciones

  @notificaciones [
    %Notif{canal: :email, usuario: "Ana", plantilla: "Bienvenida"},
    %Notif{canal: :push, usuario: "Luis", plantilla: "Recordatorio"},
    %Notif{canal: :sms, usuario: "Sofía", plantilla: "Promoción"},
    %Notif{canal: :email, usuario: "Carlos", plantilla: "Newsletter"}
  ]

  def main() do
    IO.puts("Se inicia el cliente de notificaciones")
    iniciar_nodo(@nodo_cliente)

    if Node.connect(@nodo_servidor) do
      enviar_notificaciones()
      recibir_respuestas()
    else
      IO.puts("No se pudo conectar con el nodo servidor")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp enviar_notificaciones() do
    Enum.each(@notificaciones, fn notif ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:enviar_notificacion, notif}})
    end)
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\nProceso cliente finalizado.\n")

      {usuario, canal} ->
        IO.puts("Notificación enviada a #{usuario} por canal #{canal}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
