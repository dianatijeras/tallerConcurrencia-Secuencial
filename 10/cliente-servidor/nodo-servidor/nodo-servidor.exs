defmodule NodoServidor do
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_paquetes

  def main() do
    IO.puts("Se inicia el servidor de preparación de paquetes")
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

      {cliente, {:preparar_paquete, paquete}} ->
        respuesta = preparar_paquete(paquete)
        send(cliente, respuesta)
        procesar_mensajes()
    end
  end

  defp preparar_paquete(%Paquete{id: id, peso: peso, fragil: fragil}) do
    # Simulación de pasos
    :timer.sleep(50)  # Etiquetar
    :timer.sleep(trunc(peso * 10))  # Pesar
    if fragil, do: :timer.sleep(100), else: :timer.sleep(50) 

    total_tiempo = 50 + trunc(peso * 10) + if(fragil, do: 100, else: 50)
    IO.puts("Paquete #{id} listo en #{total_tiempo} ms (frágil=#{fragil})")
    {id, total_tiempo}
  end
end

NodoServidor.main()
