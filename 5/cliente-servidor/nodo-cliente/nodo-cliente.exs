defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_reportes

  @sucursales [
    %Sucursal{id: 1, ventas_diarias: [120, 340, 560, 80]},
    %Sucursal{id: 2, ventas_diarias: [90, 210, 700, 400]},
    %Sucursal{id: 3, ventas_diarias: [300, 200, 100, 900]},
    %Sucursal{id: 4, ventas_diarias: [500, 150, 320, 450]},
    :fin
  ]

  def main() do
    IO.puts("Se inicia el cliente")
    iniciar_nodo(@nodo_cliente)
    establecer_conexion(@nodo_servidor)
    |> iniciar_produccion()
  end

  def iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp establecer_conexion(nodo_remoto) do
    Node.connect(nodo_remoto)
  end

  defp iniciar_produccion(false), do: IO.puts("No se puedo conectar al servidor")

  defp inciar_produccion(true) do
    enviar_sucursales()
    recibir_respuestas()
  end

  defp enviar_sucursales() do
    Enum.each(@sucursales, fn sucursales ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:reporte, sucursales}})
    end)
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\n Todo los reportes han sido procesados \n")
        :ok

      {id, total, top3} ->
        IO.puts("Sucursal #{id} -> total: {total}, top 3: #{inspect(top3)}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
