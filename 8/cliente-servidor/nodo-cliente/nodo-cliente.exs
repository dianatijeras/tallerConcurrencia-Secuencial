defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_backoffice

  @tareas [
    :reindex,
    :purge_cache,
    :build_sitemap,
    :backup_db,
    :optimize_images,
    :fin
  ]


  def main() do
    IO.puts("Se inicia el cliente")
    iniciar_nodo(@nodo_cliente)
    establecer_conexion(@nodo_servidor)
    |> iniciar_produccion()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp establecer_conexion(nodo_remoto) do
    Node.connect(nodo_remoto)
  end

  defp iniciar_produccion(false), do: IO.puts("No se puedo conectar al servidor")

  defp iniciar_produccion(true) do
    enviar_tareas()
    recibir_respuestas()
  end

  defp enviar_tareas() do
    Enum.each(@tareas, fn tarea ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:ejecutar, tarea}})
    end)
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\n Todas las tareas han sido procesadas \n")

      {:ok, mensaje} ->
        IO.puts(mensaje)
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
