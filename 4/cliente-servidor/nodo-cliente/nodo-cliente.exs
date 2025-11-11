defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_resenas

  @resenas [
    %Resenas{id: 1, texto: "El café estaba DELICIOSO y la atención excelente!"},
    %Resenas{id: 2, texto: "La comida fue buena, pero el servicio un poco lento."},
    %Resenas{id: 3, texto: "UN lugar muy acogedor y limpio."},
    %Resenas{id: 4, texto: "Los postres son deliciosos y el ambiente muy agradable."},
    %Resenas{id: 5, texto: "De los mejores sitios para almorzar en la ciudad."},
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

  defp iniciar_produccion(false), do: IO.puts("No se pudo conectar al servidor")

  defp iniciar_produccion(true) do
    enviar_resenas()
    recibir_respuestas()
  end

  defp enviar_resenas() do
    Enum.each(@resenas, fn resena ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:limpiar, resena}})
    end)
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\n Todas las reseñas han sido procesadas \n")
        :ok

      {:error, msg} ->
        IO.puts("Servidor respondió con un error: #{msg}")

      {id, texto_limpio} ->
        IO.puts("\t-> #{id}: #{texto_limpio}")
        recibir_respuestas()

      otro ->
        IO.puts("Mensaje desconocido del servidor: #{inspect(otro)}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
