defmodule NodoCliente do

  @nodo_cliente :"cliente@localhost"
  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_validacion


  @usuarios [
    %Usuario{email: "juan@mail.com", edad: 25, nombre: "Juan"},
    %Usuario{email: "ana@", edad: -2, nombre: "Ana"},
    %Usuario{email: "carlosgmail.com", edad: 33, nombre: "Carlos"},
    %Usuario{email: "maria@mail.com", edad: 0, nombre: ""},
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
    enviar_usuarios()
    recibir_respuestas()
  end

  defp enviar_usuarios() do
    Enum.each(@usuario, fn usuario ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:validar, usuario}})
    end)
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("\n Todas las validaciones han sido procesadas \n")
        :ok

      {:error, msg} ->
        IO.puts("Servidor respondió con error: #{msg}")
        recibir_respuestas()

      {email, :ok} ->
        IO.puts("#{email} -> :ok")
        recibir_respuestas()

      {email, {:error, errores}} ->
        IO.puts("#{email} -> #{inspect(errores)}")
        recibir_respuestas()

      otro ->
        IO.puts("Mensaje desconocido del servidor: #{inspect(otro)}")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
