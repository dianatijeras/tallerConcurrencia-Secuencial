defmodule Reportes do

  def reporte(%Sucursal{id: id, ventas_diarias: ventas}) do
    total = Enum.sum(ventas)
    top3 = ventas |> Enum.sort(:desc) |> Enum.take(3)
    :timer.sleep(Enum.random(50..120)) # Simula procesamiento pesado
    IO.puts("Reporte listo Sucursal #{id}")
    %{id: id, total: total, top3: top3}
  end

  # secuencial
  def generar_reportes_secuencial(sucursales) do
    Enum.map(sucursales, &reporte/1)
  end

  # concurrente
  def generar_reportes_concurrente(sucursales) do
    sucursales
    |> Enum.map(fn s -> Task.async(fn -> reporte(s) end) end)
    |> Enum.map(&Task.await/1)
  end

  # medir speedup
  def medir_speedup(sucursales) do
    t1 = :timer.tc(fn -> generar_reportes_secuencial(sucursales) end) |> elem(0)
    t2 = :timer.tc(fn -> generar_reportes_concurrente(sucursales) end) |> elem(0)

    speedup = Float.round(t1 / t2, 2)
    IO.puts("\nTiempo secuencial: #{t1 / 1000} ms")
    IO.puts("Tiempo concurrente: #{t2 / 1000} ms")
    IO.puts("Speedup: #{speedup}x")
  end

  # lista de sucursales datos de prueba
  def lista_sucursales do
    [
      %Sucursal{id: 1, ventas_diarias: [120, 340, 560, 80]},
      %Sucursal{id: 2, ventas_diarias: [90, 210, 700, 400]},
      %Sucursal{id: 3, ventas_diarias: [300, 200, 100, 900]},
      %Sucursal{id: 4, ventas_diarias: [500, 150, 320, 450]}
    ]
  end

end

Reportes.medir_speedup(Reportes.lista_sucursales())
