defmodule Resenas do


  def limpiar(%Review{id: id, texto: texto}) do
    texto
    |> String.downcase()
    |> quitar_tildes()
    |> quitar_stopwords()
    |> then(fn limpio ->
      :timer.sleep(Enum.random(5..15)) # simula trabajo variable
      {id, limpio}
    end)
  end

  # Quitar tildes de vocales
  defp quitar_tildes(texto) do
    texto
    |> String.replace(~r/[á]/u, "a")
    |> String.replace(~r/[é]/u, "e")
    |> String.replace(~r/[í]/u, "i")
    |> String.replace(~r/[ó]/u, "o")
    |> String.replace(~r/[ú]/u, "u")
  end

  # Quitar stopwords comunes
  defp quitar_stopwords(texto) do
    stopwords = ["el", "la", "de", "y", "en", "un", "una", "los", "las", "a", "que"]
    palabras =
      texto
      |> String.split(~r/\W+/)
      |> Enum.reject(&(&1 in stopwords))
      |> Enum.join(" ")

    String.trim(palabras)
  end

  # secuencial
  def limpieza_secuencial(reviews) do
    Enum.map(reviews, &limpiar/1)
  end

  # concurrente
  def limpieza_concurrente(reviews) do
    reviews
    |> Enum.map(fn r -> Task.async(fn -> limpiar(r) end) end)
    |> Task.await_many()
  end

  # datos de prueba
  def lista_reviews do
    [
      %Review{id: 1, texto: "El café estaba DELICIOSO y la atención excelente!"},
      %Review{id: 2, texto: "La comida fue buena, pero el servicio un poco lento."},
      %Review{id: 3, texto: "UN lugar muy acogedor y limpio."},
      %Review{id: 4, texto: "Los postres son deliciosos y el ambiente muy agradable."},
      %Review{id: 5, texto: "De los mejores sitios para almorzar en la ciudad."}
    ]
  end

  # método iniciar
   def iniciar do
    reseñas = lista_reviews()

    # Ejecución secuencial
    IO.puts("\n LIMPIEZA DE RESEÑAS - SECUENCIAL ")
    {t1, res1} = :timer.tc(fn -> limpieza_secuencial(reseñas) end)
    Enum.each(res1, fn {id, texto} -> IO.puts(" #{id}: #{texto}") end)
    IO.puts("Tiempo total secuencial: #{t1} μs\n")

    # Ejecución concurrente
    IO.puts(" LIMPIEZA DE RESEÑAS - CONCURRENTE ")
    {t2, res2} = :timer.tc(fn -> limpieza_concurrente(reseñas) end)
    Enum.each(res2, fn {id, texto} -> IO.puts(" #{id}: #{texto}") end)
    IO.puts("Tiempo total concurrente: #{t2} μs\n")

    speedup = Float.round(t1 / t2, 2)
    IO.puts("Speedup aproximado: #{speedup}x\n")
    IO.puts("Limpieza de reseñas terminada.\n")
  end

end

Resenas.iniciar()
