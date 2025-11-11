defmodule ValidarUsuarios do

  def validar(%Usuario{email: email, edad: edad, nombre: nombre}) do
    errores = []

    errores =
      if String.contains?(email, "@"), do: errores, else: ["Email inválido" | errores]

    errores =
      if edad >= 0, do: errores, else: ["Edad negativa" | errores]

    errores =
      if String.trim(nombre) != "", do: errores, else: ["Nombre vacío" | errores]

    :timer.sleep(Enum.random(3..10))  # Simula procesamiento

    if errores == [] do
      {email, :ok}
    else
      {email, {:error, Enum.reverse(errores)}}
    end
  end

  # Secuencial
  def validar_secuencial(usuarios) do
    Enum.map(usuarios, &validar/1)
  end

  # Concurrente
  def validar_concurrente(usuarios) do
    usuarios
    |> Enum.map(fn u -> Task.async(fn -> validar(u) end) end)
    |> Task.await_many()
  end


  # datos de prueba
  def lista_usuarios do
    [
      %Usuario{email: "juan@mail.com", edad: 25, nombre: "Juan"},
      %Usuario{email: "ana@", edad: -2, nombre: "Ana"},
      %Usuario{email: "carlosgmail.com", edad: 33, nombre: "Carlos"},
      %Usuario{email: "maria@mail.com", edad: 0, nombre: ""}
    ]
  end

  # método iniciar
  def iniciar do
    usuarios = lista_usuarios()

    IO.puts("\nValidación de usuarios SECUENCIAL:")
    {t1, resultados1} = :timer.tc(fn -> validar_secuencial(usuarios) end)
    Enum.each(resultados1, fn {email, resultado} ->
      IO.puts(" #{email} -> #{inspect(resultado)}")
    end)

    IO.puts("\n\n")

    IO.puts("Validación de usuarios CONCURRENTE:")
    {t2, resultados2} = :timer.tc(fn -> validar_concurrente(usuarios) end)
    Enum.each(resultados2, fn {email, resultado} ->
      IO.puts(" #{email} -> #{inspect(resultado)}")
    end)

    speedup = Float.round(t1 / t2, 2)

    IO.puts("\n RESUMEN ")
    IO.puts("Tiempo secuencial: #{t1 / 1000} ms")
    IO.puts("Tiempo concurrente: #{t2 / 1000} ms")
    IO.puts("Speedup: #{speedup}x\n")

    IO.puts("Validación terminada.\n")
  end
end

ValidarUsuarios.iniciar()
