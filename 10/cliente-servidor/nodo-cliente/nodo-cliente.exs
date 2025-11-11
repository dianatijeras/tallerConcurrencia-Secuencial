defmodule NodoCliente do
  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_paquetes

  @paquetes [
    %Paquete{id: 1, peso: 5.2, fragil: true},
    %Paquete{id: 2, peso: 3.5, fragil: false},
    %Paquete{id: 3, peso: 2.8, fragil: true},
    %Paquete{id: 4, peso: 4.0, fragil: false}
  ]

  def main() do
    IO.puts("Se inicia el cliente de preparación de paquetes")
    iniciar_nodo(@nodo_cliente)

    if Node.connect(@nodo_servidor) do
      enviar_paquetes()
      recibir_respuestas()
    else
      IO.puts("No se pudo conectar con el nodo servidor")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp enviar_paquetes() do
    Enum.each(@paquetes, fn paquete ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:preparar_paquete, paquete}})
    end)
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\nProceso cliente finalizado.\n")

      {id, tiempo} ->
        IO.puts("Paquete #{id} preparado en #{tiempo} ms")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
