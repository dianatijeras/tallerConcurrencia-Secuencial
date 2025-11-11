defmodule PreparacionPaquetes do
  # Simula el proceso de preparación de un paquete
  def preparar(%Paquete{id: id, peso: peso, fragil: fragil}) do
    # etiquetar
    :timer.sleep(50)

    # pesar (según peso tarda más)
    :timer.sleep(trunc(peso * 10))

    # embalar (si es frágil, tarda más)
    if fragil, do: :timer.sleep(100), else: :timer.sleep(50)

    total_tiempo = 50 + trunc(peso * 10) + if(fragil, do: 100, else: 50)
    IO.puts("Paquete #{id} listo en #{total_tiempo} ms (fragil=#{fragil})")
    {id, total_tiempo}
  end

  # Procesamiento secuencial
  def preparar_secuencial(paquetes) do
    Enum.map(paquetes, &preparar/1)
  end

  # Procesamiento concurrente
  def preparar_concurrente(paquetes) do
    Enum.map(paquetes, fn p ->
      Task.async(fn -> preparar(p) end)
    end)
    |> Task.await_many()
  end

  # Lista de paquetes simulada
  def lista_paquetes do
    [
      %Paquete{id: 1, peso: 5.2, fragil: true},
      %Paquete{id: 2, peso: 3.5, fragil: false},
      %Paquete{id: 3, peso: 2.8, fragil: true},
      %Paquete{id: 4, peso: 4.0, fragil: false}
    ]
  end

  # Método iniciar
  def iniciar do
    paquetes = lista_paquetes()

    # Ejecución secuencial
    {t1, resultado1} = :timer.tc(fn -> preparar_secuencial(paquetes) end)
    IO.puts("\n PREPARACIÓN SECUENCIAL ")
    Enum.each(resultado1, fn {id, ms} -> IO.puts("Paquete #{id} -> #{ms} ms") end)

    # Ejecución concurrente
    {t2, resultado2} = :timer.tc(fn -> preparar_concurrente(paquetes) end)
    IO.puts("\n PREPARACIÓN CONCURRENTE ")
    Enum.each(resultado2, fn {id, ms} -> IO.puts("Paquete #{id} -> #{ms} ms") end)

    # Resumen final
    speedup = Float.round(t1 / t2, 2)
    IO.puts("""

     RESUMEN
    Tiempo secuencial: #{Float.round(t1 / 1000, 2)} ms
    Tiempo concurrente: #{Float.round(t2 / 1000, 2)} ms
    Speedup: #{speedup}x

    Preparación de paquetes completada.
    """)
  end
end

PreparacionPaquetes.iniciar()
