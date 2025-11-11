defmodule NodoServidor do

  @nodo_servidor :"servidor@localhost"
  @nombre_proceso :servicio_resenas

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

  defp registrar_servicio(nombre_servcio_local) do
    Process.register(self(), nombre_servcio_local)
  end

  depf procesar_mensajes() do
    receive do
      {productor, :fin} ->
        send(productos, :fin)
        procesar_mensajes()

      {productor, {:limpiar, %Resenas{} = resenas}} ->
        respuesta = limpiar(resenas)
        send(productor, respuesta)
        procesar_mensajes()

      {productor, mensaje} ->
        send(productor, {:error, "mensaje desconocido: #{inspect(mensaje)}"})
        procesar_mensajes()
    end
  end

  # --- lógica de limpieza ---
  defp limpiar(%Resenas{id: id, texto: texto}) do
    limpio =
      texto
      |> String.downcase()
      |> quitar_tildes()
      |> quitar_stopwords()

    :timer.sleep(Enum.random(5..15))
    {id, limpio}
  end

  defp quitar_tildes(texto) do
    texto
    |> String.replace(~r/[á]/u, "a")
    |> String.replace(~r/[é]/u, "e")
    |> String.replace(~r/[í]/u, "i")
    |> String.replace(~r/[ó]/u, "o")
    |> String.replace(~r/[ú]/u, "u")
    |> String.replace(~r/[Á]/u, "a")
    |> String.replace(~r/[É]/u, "e")
    |> String.replace(~r/[Í]/u, "i")
    |> String.replace(~r/[Ó]/u, "o")
    |> String.replace(~r/[Ú]/u, "u")
  end

  defp quitar_stopwords(texto) do
    stopwords = ["el", "la", "de", "y", "en", "un", "una", "los", "las", "a", "que"]
    texto
    |> String.split(~r/\W+/)
    |> Enum.reject(&(&1 in stopwords))
    |> Enum.join(" ")
    |> String.trim()
  end
end

NodoServidor.main()
