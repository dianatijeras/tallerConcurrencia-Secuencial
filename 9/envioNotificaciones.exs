defmodule EnvioNotificaciones do
  # Simula envío según canal
  def enviar(%Notif{canal: canal, usuario: usuario, plantilla: plantilla}) do
    delay = case canal do
      :email -> 80
      :push -> 50
      :sms -> 100
      _ -> 60
    end

    :timer.sleep(delay)

    IO.puts("Enviada a #{usuario} (canal #{canal}) con plantilla '#{plantilla}'")
    {usuario, canal}
  end

  # Secuencial
  def enviar_secuencial(notificaciones) do
    Enum.map(notificaciones, &enviar/1)
  end

  # Concurrente
  def enviar_concurrente(notificaciones) do
    Enum.map(notificaciones, fn notif ->
      Task.async(fn -> enviar(notif) end)
    end)
    |> Task.await_many()
  end

  # Lista de notificaciones simuladas
  def lista_notificaciones do
    [
      %Notif{canal: :email, usuario: "Ana", plantilla: "Bienvenida"},
      %Notif{canal: :push, usuario: "Luis", plantilla: "Recordatorio"},
      %Notif{canal: :sms, usuario: "Sofía", plantilla: "Promoción"},
      %Notif{canal: :email, usuario: "Carlos", plantilla: "Newsletter"}
    ]
  end

  # Método iniciar
  def iniciar do
    notificaciones = lista_notificaciones()

    # Secuencial
    {t1, _} = :timer.tc(fn -> enviar_secuencial(notificaciones) end)
    IO.puts("\n--- ENVÍO SECUENCIAL ---")
    Enum.each(notificaciones, fn %Notif{usuario: u, canal: c} ->
      IO.puts("Notificación enviada a #{u} (#{c})")
    end)

    # Concurrente
    {t2, _} = :timer.tc(fn -> enviar_concurrente(notificaciones) end)
    IO.puts("\n--- ENVÍO CONCURRENTE ---")
    Enum.each(notificaciones, fn %Notif{usuario: u, canal: c} ->
      IO.puts("Notificación enviada a #{u} (#{c})")
    end)

    # Resumen
    speedup = Float.round(t1 / t2, 2)
    IO.puts("""

     RESUMEN 
    Tiempo secuencial: #{Float.round(t1 / 1000, 2)} ms
    Tiempo concurrente: #{Float.round(t2 / 1000, 2)} ms
    Speedup: #{speedup}x

    Envío de notificaciones completado.
    """)
  end
end

EnvioNotificaciones.iniciar()
