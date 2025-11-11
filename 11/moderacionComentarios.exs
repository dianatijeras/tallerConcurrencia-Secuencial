defmodule ModeracionComentarios do
  # Lista de palabras prohibidas
  @palabras_prohibidas ["odio", "spam", "tonto", "maldición"]

  # Reglas de moderación
  def moderar(%Comentario{id: id, texto: texto}) do
    :timer.sleep(Enum.random(5..12))

    texto_down = String.downcase(texto)

    cond do
      Enum.any?(@palabras_prohibidas, &String.contains?(texto_down, &1)) ->
        IO.puts("Comentario #{id} rechazado (palabras prohibidas).")
        {id, :rechazado}

      String.length(texto) < 5 ->
        IO.puts("Comentario #{id} rechazado (demasiado corto).")
        {id, :rechazado}

      String.contains?(texto, "http") ->
        IO.puts("Comentario #{id} rechazado (contiene link).")
        {id, :rechazado}

      true ->
        IO.puts("Comentario #{id} aprobado.")
        {id, :aprobado}
    end
  end

  # Secuencial
  def moderar_secuencial(comentarios) do
    Enum.map(comentarios, &moderar/1)
  end

  # Concurrente
  def moderar_concurrente(comentarios) do
    Enum.map(comentarios, fn c ->
      Task.async(fn -> moderar(c) end)
    end)
    |> Task.await_many()
  end

  # Lista de comentarios simulada
  def lista_comentarios do
    [
      %Comentario{id: 1, texto: "Excelente producto, muy útil!"},
      %Comentario{id: 2, texto: "Odio este servicio"},
      %Comentario{id: 3, texto: "Visita mi web http://spam.com"},
      %Comentario{id: 4, texto: "Bien"},
      %Comentario{id: 5, texto: "Muy buen soporte y rápido"}
    ]
  end

  # Método iniciar
  def iniciar do
    comentarios = lista_comentarios()

    # Ejecución secuencial
    {t1, resultado1} = :timer.tc(fn -> moderar_secuencial(comentarios) end)
    IO.puts("\n--- MODERACIÓN SECUENCIAL ---")
    Enum.each(resultado1, fn {id, estado} ->
      IO.puts("Comentario #{id} -> #{estado}")
    end)

    # Ejecución concurrente
    {t2, resultado2} = :timer.tc(fn -> moderar_concurrente(comentarios) end)
    IO.puts("\n--- MODERACIÓN CONCURRENTE ---")
    Enum.each(resultado2, fn {id, estado} ->
      IO.puts("Comentario #{id} -> #{estado}")
    end)

    # Resumen
    speedup = Float.round(t1 / t2, 2)
    IO.puts("""

     RESUMEN 
    Tiempo secuencial: #{Float.round(t1 / 1000, 2)} ms
    Tiempo concurrente: #{Float.round(t2 / 1000, 2)} ms
    Speedup: #{speedup}x

    Moderación de comentarios completada.
    """)
  end
end

ModeracionComentarios.iniciar()
