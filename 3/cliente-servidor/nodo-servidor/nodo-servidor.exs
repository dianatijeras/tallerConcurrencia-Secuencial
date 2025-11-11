defmodule NodoServidor do

  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_cocina

  def main() do
    IO.puts("Se inicia el servidor")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_mensajes()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp registrar_servicio(nombre_servicio_local), do:
    Process.register(self(), nombre_servicio_local)

  defp procesar_mensajes() do
    receive do
      {cliente, :fin} ->
        send(cliente, :fin)

      {cliente, orden} ->
        respuesta = preparar_orden(orden)
        send(cliente, respuesta)
        procesar_mensajes()
    end
  end

  defp preparar_orden(%{id: id, item: item, prep_ms: prep_ms}) do
    :timer.sleep(prep_ms)
    "Orden #{id}: #{item} lista en #{prep_ms} ms"
  end
end

NodoServidor.main()
