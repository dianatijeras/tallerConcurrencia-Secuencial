defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_cocina

  @ordenes [
    %{id: 1, item: "Café Latte", prep_ms: 600},
    %{id: 2, item: "Capuchino", prep_ms: 800},
    %{id: 3, item: "Té Verde", prep_ms: 400},
    %{id: 4, item: "Sandwich", prep_ms: 1000},
    %{id: 5, item: "Croissant", prep_ms: 700},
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

  defp establecer_conexion(nodo_remoto), do: Node.connect(nodo_remoto)

  defp iniciar_produccion(false), do: IO.puts("No se pudo conectar al servidor")

  defp iniciar_produccion(true) do
    enviar_ordenes()
    recibir_respuestas()
  end

  defp enviar_ordenes() do
    Enum.each(@ordenes, fn orden ->
      send({@nombre_proceso, @nodo_servidor}, {self(), orden})
    end)
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Todas las ordenes han sido procesadas \n")

      respuesta ->
        IO.puts("\t-> #{respuesta}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
