efmodule NodoServidor do
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_notificaciones

  def main() do
    IO.puts("Se inicia el servidor de notificaciones")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_mensajes()
  end

  def iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp registrar_servicio(nombre_servicio_local), do:
    Process.register(self(), nombre_servicio_local)

  defp procesar_mensajes() do
    receive do
      {cliente, :fin} ->
        send(cliente, :fin)
        IO.puts("Servidor finalizó conexión")

      {cliente, {:enviar_notificacion, notif}} ->
        respuesta = enviar_notificacion(notif)
        send(cliente, respuesta)
        procesar_mensajes()
    end
  end

  defp enviar_notificacion(%Notif{canal: canal, usuario: usuario, plantilla: plantilla}) do
    delay = case canal do
      :email -> 80
      :push -> 50
      :sms -> 100
      _ -> 60
    end

    :timer.sleep(delay)
    IO.puts("Enviada a #{usuario} (canal #{canal}) con plantilla '#{plantilla}'")
    {usuario, canal}
  end
end

NodoServidor.main()
