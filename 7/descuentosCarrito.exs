defmodule Producto do
  defstruct [:nombre, :categoria, :precio, :cantidad]
end

defmodule Carrito do
  defstruct [:id, :items, :cupon]
end

defmodule DescuentosCarrito do

  # Aplica las reglas de descuento a cada carrito
  def total_con_descuentos(%Carrito{id: id, items: items, cupon: cupon}) do
    # Total base
    total_base = Enum.reduce(items, 0, fn i, acc -> acc + i.precio * i.cantidad end)

    # Descuento por categoría
    desc_categoria =
      Enum.filter(items, fn i -> i.categoria == "tecnología" end)
      |> Enum.reduce(0, fn i, acc -> acc + (i.precio * i.cantidad * 0.10) end)

    # Promoción 2x1 en "ropa"
    desc_ropa =
      Enum.filter(items, fn i -> i.categoria == "ropa" end)
      |> Enum.reduce(0, fn i, acc -> acc + div(i.cantidad, 2) * i.precio end)

    # Cupón general
    desc_cupon =
      case cupon do
        "DESC10" -> total_base * 0.10
        "DESC20" -> total_base * 0.20
        _ -> 0
      end

    total_final = total_base - (desc_categoria + desc_ropa + desc_cupon)

    :timer.sleep(Enum.random(5..15))

    IO.puts("Carrito #{id} procesado. Total final: #{Float.round(total_final, 2)}")

    {id, Float.round(total_final, 2)}
  end

  # Procesamiento secuencial
  def descuentos_secuencial(carritos) do
    Enum.map(carritos, &total_con_descuentos/1)
  end

  # Procesamiento concurrente
  def descuentos_concurrente(carritos) do
    carritos
    |> Enum.map(fn c -> Task.async(fn -> total_con_descuentos(c) end) end)
    |> Task.await_many()
  end

  # Datos de prueba
  def lista_carritos do
    [
      %Carrito{
        id: 1,
        cupon: "DESC10",
        items: [
          %Producto{nombre: "Celular", categoria: "tecnología", precio: 800.0, cantidad: 1},
          %Producto{nombre: "Camisa", categoria: "ropa", precio: 50.0, cantidad: 2}
        ]
      },
      %Carrito{
        id: 2,
        cupon: "DESC20",
        items: [
          %Producto{nombre: "Portátil", categoria: "tecnología", precio: 1200.0, cantidad: 1},
          %Producto{nombre: "Pantalón", categoria: "ropa", precio: 70.0, cantidad: 3}
        ]
      },
      %Carrito{
        id: 3,
        cupon: "",
        items: [
          %Producto{nombre: "Zapatos", categoria: "ropa", precio: 100.0, cantidad: 1},
          %Producto{nombre: "Mouse", categoria: "tecnología", precio: 25.0, cantidad: 2}
        ]
      }
    ]
  end

  # Método principal
  def iniciar do
    carritos = lista_carritos()

    IO.puts("\nAplicación de descuentos SECUENCIAL:")
    {t1, resultados1} = :timer.tc(fn -> descuentos_secuencial(carritos) end)
    Enum.each(resultados1, fn {id, total} ->
      IO.puts(" Carrito #{id} -> Total final: #{total}")
    end)

    IO.puts("\n\nAplicación de descuentos CONCURRENTE:")
    {t2, resultados2} = :timer.tc(fn -> descuentos_concurrente(carritos) end)
    Enum.each(resultados2, fn {id, total} ->
      IO.puts(" Carrito #{id} -> Total final: #{total}")
    end)

    speedup = Float.round(t1 / t2, 2)
    IO.puts("\n RESUMEN ")
    IO.puts("Tiempo secuencial: #{t1 / 1000} ms")
    IO.puts("Tiempo concurrente: #{t2 / 1000} ms")
    IO.puts("Speedup: #{speedup}x\n")

    IO.puts("Procesamiento de carritos terminado.\n")
  end
end

DescuentosCarrito.iniciar()
