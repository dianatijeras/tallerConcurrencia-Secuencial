defmodule PrecioIva do

  def precio_con_iva(%Producto{nombre: nombre, stock: stock, precio: precio, iva: iva}) do
    precio_iva = precio * (1 + iva)

    :timer.sleep(50)

    {nombre, Float.round(precio_iva, 2)}
  end

  #Secuencial
  def precios_con_iva_secuencial(productos) do
    Enum.map(productos, &precio_con_iva/1)
    |> Enum.sort_by(fn {_nombre, precio_iva} -> precio_iva end)
  end

  #Concurrente
  def precios_con_iva_concurrente(productos) do
    Enum.map(productos, fn producto ->
      Task.async(fn -> precio_con_iva(producto) end)
    end)
    |> Task.await_many()
    |>Enum.sort_by(fn {_nombre, precio_iva} -> precio_iva end)
  end

  # Datos de prueba
  def lista_productos do
    [
      %Producto{nombre: "arroz", stock: 30, precio: 1500.0, iva: 0.19},
      %Producto{nombre: "frijoles", stock: 20, precio: 1200.0, iva: 0.19},
      %Producto{nombre: "lentejas", stock: 15, precio: 1000.0, iva: 0.19},
      %Producto{nombre: "azucar", stock: 25, precio: 2000.0, iva: 0.19}
    ]
  end

  # Método iniciar
  def iniciar do
    productos = lista_productos()

    inventario1 = precios_con_iva_secuencial(productos)
    IO.puts("\nInventario de productos SECUENCIAL: ")
    Enum.each(inventario1, fn {nombre, precio_iva} ->
      IO.puts(" #{nombre} - #{precio_iva} ")
    end)

    IO.puts("\n\n\n\n")

  inventario2 = precios_con_iva_concurrente(productos)
    IO.puts("\nInventario de productos CONCURRENTE: ")
    Enum.each(inventario2, fn {nombre, precio_iva} ->
      IO.puts(" #{nombre} - #{precio_iva} ")
    end)

    IO.puts("\nInventario TERMINADO.\n")
  end

end

PrecioIva.iniciar()
