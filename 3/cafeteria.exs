defmodule Cafeteria do

  def preparar_orden(%Orden{id: id, item: item, prep_ms: prep_ms}) do
    :timer.sleep(prep_ms)
    {item, "#{prep_ms} ms"}
  end

  def preparar_secuencial(ordenes) do
    Enum.map(ordenes, &preparar_orden/1)
  end

  def preparar_concurrente(ordenes) do
    ordenes
    |> Enum.map(fn orden ->
      Task.async(fn -> preparar_orden(orden) end)
    end)
    |> Task.await_many()
  end

  def lista_ordenes do
    [
      %Orden{id: 1, item: "Café Latte", prep_ms: 600},
      %Orden{id: 2, item: "Capuchino", prep_ms: 800},
      %Orden{id: 3, item: "Té Verde", prep_ms: 400},
      %Orden{id: 4, item: "Sandwich", prep_ms: 1000},
      %Orden{id: 5, item: "Croissant", prep_ms: 700}
    ]
  end

  def iniciar do
    ordenes = lista_ordenes()

    IO.puts("\n PIPELINE DE COCINA - SECUENCIAL")
    {t1, tickets1} = :timer.tc(fn -> preparar_secuencial(ordenes) end)
    Enum.each(tickets1, fn {item, tiempo} -> IO.puts(" #{item} -> #{tiempo}") end)
    IO.puts("Tiempo total secuencial: #{t1} μs\n")

    IO.puts(" PIPELINE DE COCINA - CONCURRENTE ")
    {t2, tickets2} = :timer.tc(fn -> preparar_concurrente(ordenes) end)
    Enum.each(tickets2, fn {item, tiempo} -> IO.puts(" #{item} -> #{tiempo}") end)
    IO.puts("Tiempo total concurrente: #{t2} μs\n")

    speedup = Float.round(t1 / t2, 2)
    IO.puts("Speedup aproximado: #{speedup}x\n")
    IO.puts("Preparación terminada.\n")
  end

end

Cafeteria.iniciar()
