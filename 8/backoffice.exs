defmodule Backoffice do
  # Simulación del trabajo de cada tarea de backoffice
  def ejecutar(tarea) do
    tiempo =
      case tarea do
        :reindex -> 120
        :purge_cache -> 80
        :build_sitemap -> 100
        :backup_db -> 150
        :optimize_images -> 90
        _ -> 50
      end

    :timer.sleep(tiempo)
    IO.puts("OK tarea #{tarea}")
    tarea
  end

  # Ejecución secuencial
  def ejecutar_tareas_secuencial(tareas) do
    Enum.map(tareas, &ejecutar/1)
  end

  # Ejecución concurrente
  def ejecutar_tareas_concurrente(tareas) do
    tareas
    |> Enum.map(fn tarea -> Task.async(fn -> ejecutar(tarea) end) end)
    |> Task.await_many()
  end

  # Lista de tareas del día
  def lista_tareas do
    [:reindex, :purge_cache, :build_sitemap, :backup_db, :optimize_images]
  end

  # Método iniciar
  def iniciar do
    tareas = lista_tareas()

    # Ejecución secuencial
    IO.puts("\nEJECUCIÓN SECUENCIAL DE TAREAS:")
    {tiempo_seq, _} = :timer.tc(fn -> ejecutar_tareas_secuencial(tareas) end)
    IO.puts("Tareas de backoffice completadas secuencialmente.\n")

    # Ejecución concurrente
    IO.puts("\nEJECUCIÓN CONCURRENTE DE TAREAS:")
    {tiempo_conc, _} = :timer.tc(fn -> ejecutar_tareas_concurrente(tareas) end)
    IO.puts("Tareas de backoffice completadas concurrentemente.\n")

    # Calcular speedup
    speedup = tiempo_seq / tiempo_conc
    IO.puts("\n RESUMEN ")
    IO.puts("Tiempo secuencial: #{Float.round(tiempo_seq / 1000, 3)} ms")
    IO.puts("Tiempo concurrente: #{Float.round(tiempo_conc / 1000, 3)} ms")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")

    IO.puts("Orquestación de tareas terminada.")
  end
end


Backoffice.iniciar()
