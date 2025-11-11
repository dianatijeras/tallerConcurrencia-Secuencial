defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_precios_iva

  @productos [
    %{nombre: "arroz", precio: 1500.0, iva: 0.19},
      %{nombre: "frijoles", precio: 1200.0, iva: 0.19},
      %{nombre: "lentejas", precio: 1000.0, iva: 0.19},
      %{nombre: "azucar", precio: 2000.0, iva: 0.19}
  ]

  def main() do
    IO.puts("Se inicia el cliente")
    iniciar_nodo(@nodo_cliente)
    if Node.connect(@nodo_servidor) do
      enviar_productos()
      recibir_respuestas()
    else
      IO.puts("No se pudo conectar al servidor")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp enviar_productos() do
    Enum.each(@productos, fn producto ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:calcular_iva, producto}})
    end)
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Proceso cliente finalizado \n")
      {nombre, precio_final} ->
        IO.puts("Producto: #{nombre} - Precio con IVA: #{precio_final}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
