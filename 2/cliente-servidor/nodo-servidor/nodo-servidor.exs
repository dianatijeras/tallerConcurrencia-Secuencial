defmodule NodoServidor do
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_precios_iva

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
        IO.puts("Servidor finalizo conexion")
      {cliente, {:calcular_iva, producto}} ->
        respuesta = calcular_precio_iva(producto)
        send(cliente, respuesta)
        procesar_mensajes()
    end
  end

  defp calcular_precio_iva(%{nombre: nombre, precio: precio, iva: iva}) do
    :timer.sleep(50)
    precio_final = Float.round(precio * (1 + iva), 2)
    {nombre, precio_final}
  end
end

NodoServidor.main()
