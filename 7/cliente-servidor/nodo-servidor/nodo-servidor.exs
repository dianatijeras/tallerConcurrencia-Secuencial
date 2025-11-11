defmodule NodoServidor do

  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_validacion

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
      {productor, :fin} ->
        # confirma fin al productor y continúa escuchando
        send(productor, :fin)
        IO.puts(" Servidor recibió FIN del cliente.")
        procesar_mensajes()

      {productor, {:validar, %Usuario{} = usuario}} ->
        respuesta = validar(usuario)
        send(productor, respuesta)
        procesar_mensajes()

      {productor, mensaje} ->
        send(productor, {:error, "mensaje desconocido: #{inspect(mensaje)}"})
        procesar_mensajes()
    end
  end

  # Lógica de validación
  defp validar(%Usuario{email: email, edad: edad, nombre: nombre}) do
    errores = []

    errores =
      if String.contains?(to_string(email), "@"), do: errores, else: ["Email inválido" | errores]

    errores =
      if is_integer(edad) and edad >= 0, do: errores, else: ["Edad negativa o inválida" | errores]

    errores =
      if String.trim(to_string(nombre)) != "", do: errores, else: ["Nombre vacío" | errores]

    :timer.sleep(Enum.random(3..10))

    if errores == [], do: {email, :ok}, else: {email, {:error, Enum.reverse(errores)}}
  end
end


NodoServidor.main()
