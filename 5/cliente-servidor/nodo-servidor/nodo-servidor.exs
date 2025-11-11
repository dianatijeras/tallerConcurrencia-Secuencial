defmodule NodoServidor do

  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_reportes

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
    recesive do
      {productor, :fin} ->
        send(productos, :fin)
        procesar_mensajes()

      {productor, {:reporte, %Sucursal{} = sucursal}} ->
        respuesta = generar_reporte(sucursal)
        send(productos, respuesta)
        procesar_mensajes()

      otro ->
        IO.puts("Mensaje desconocido: #{inspect(otro)}")
        procesar_mensajes
    end
  end


  # Lógica de generación de reporte

  defp generar_reporte(%Sucursal{id: id, ventas_diarias: ventas}) do
    total = Enum.sum(ventas)
    top3 = ventas |> Enum.sort(:desc) |> Enum.take(3)
    :timer.sleep(Enum.random(50..120)) # Simula procesamiento
    IO.puts("📄 Reporte listo Sucursal #{id}")
    {id, total, top3}
  end
end
NodoServidor.main()
