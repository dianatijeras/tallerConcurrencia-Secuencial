defmodule NodoServidor do

  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_backoffice

  def main() do
    IO.puts("Se inicia el servidor")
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

      {cliente, {:ejecutar_tarea, tarea}} ->
        ejecutar_tarea(tarea)
        send(cliente, {:ok, "OK tarea #{tarea}"})
        procesar_mensajes()
    end
  end

  defp ejecutar_tarea(tarea) do
    tiempo =
      case tarea do
        :reindex -> 120
        :purge_cache -> 80
        :build_sitemap -> 100
        :backup_db -> 150
        :optimize_images -> 90
        _ -> 50
      end

    :timer.sleep(tiempo)
  end

end

NodoServidor.main()
