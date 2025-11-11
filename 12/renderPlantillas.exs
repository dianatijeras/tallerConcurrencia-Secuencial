defmodule RenderPlantillas do
  alias Tpl

  def iniciar() do
    plantillas = [
      %Tpl{id: 1, nombre: "tpl1", vars: %{"nombre" => "Ana", "pedido" => "123", "estado" => "en camino"}},
      %Tpl{id: 2, nombre: "tpl2", vars: %{"nombre" => "Luis", "pedido" => "456", "estado" => "entregado"}},
      %Tpl{id: 3, nombre: "tpl3", vars: %{"nombre" => "Marta", "pedido" => "789", "estado" => "preparándose"}}
    ]

    IO.puts("\nRenderizado SECUENCIAL:")
    {t1, _} = :timer.tc(fn ->
      Enum.each(plantillas, fn tpl ->
        {id, html} = Tpl.render(tpl)
        IO.puts("Plantilla #{id} renderizada: #{html}")
      end)
    end)

    IO.puts("\nRenderizado CONCURRENTE:")
    {t2, _} = :timer.tc(fn ->
      plantillas
      |> Enum.map(fn tpl -> Task.async(fn -> Tpl.render(tpl) end) end)
      |> Enum.map(fn task ->
        {id, html} = Task.await(task)
        IO.puts("Plantilla #{id} renderizada: #{html}")
      end)
    end)

    IO.puts("\n RESUMEN ")
    IO.puts("Tiempo secuencial: #{Float.round(t1 / 1000, 3)} ms")
    IO.puts("Tiempo concurrente: #{Float.round(t2 / 1000, 3)} ms")
    IO.puts("Speedup: #{Float.round(t1 / t2, 2)}x\n")
  end
end

RenderPlantillas.iniciar()
