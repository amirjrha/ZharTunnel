<a name="zhartunnel"></a>

<p align="center">
  <img src="../assets/mark.svg" alt="" width="64" height="64">
</p>

<h1 align="center">ZharTunnel</h1>

<p align="center">A self-hosted dashboard for TCP tunnels, port mappings and live traffic.</p>

<p align="center">
  <a href="#فارسی"><strong>راهنمای فارسی</strong></a> &nbsp; · &nbsp;
  <a href="#english"><strong>English guide</strong></a> &nbsp; · &nbsp;
  <a href="#русский"><strong>Инструкция на русском</strong></a>
</p>

<p align="center">
  <a href="https://github.com/amirjrha/ZharTunnel/releases/download/v1.0.0-rc.3/ZharTunnel.zip">Download ZharTunnel.zip</a> &nbsp; · &nbsp;
  <a href="https://github.com/amirjrha/ZharTunnel/releases/tag/v1.0.0-rc.3">v1.0.0-rc.3</a> &nbsp; · &nbsp;
  Linux AMD64 &amp; ARM64
</p>

![ZharTunnel dashboard with server status, active tunnels and traffic history](../assets/dashboard.png)

<div dir="rtl" lang="fa">

## فارسی

با ZharTunnel می‌توانید از یک پنل، تونل‌های TCP را مدیریت کنید، پورت‌ها را به سرویس‌های سرور دیگر وصل کنید و میزان ترافیک را ببینید. در این راهنما **پنل** روی سرور ورودی و **Agent** روی سروری نصب می‌شود که سرویس مقصد را اجرا می‌کند.

### ۱. آماده‌سازی هر دو سرور

دو سرور مجزا با Ubuntu 24.04، سرویس systemd و دسترسی sudo آماده کنید. برای هر سرور یک پنجره SSH باز کنید و تا پایان نصب باز نگه دارید. اگر قبلاً برنامه را نصب کرده‌اید، ابتدا [راهنمای پشتیبان‌گیری و ارتقا](../README.fa.md) را بخوانید.

در همه مراحل به‌جای `panel.example.org` دامنه خودتان را بنویسید. رکورد A را به IPv4 سرور پنل وصل کنید. فقط در صورت فعال بودن IPv6 رکورد AAAA بسازید. برای راه‌اندازی HTTPS با Caddy، پورت‌های TCP شماره ۸۰ و ۴۴۳ باید از اینترنت در دسترس باشند. پورت ۸۸۴۴ را عمومی نکنید.

دستور زیر را در **هر دو پنجره** اجرا کنید. پس از دیدن `ZharTunnel.zip: OK` و استخراج موفق، در پوشه نصب خواهید بود. اگر بررسی فایل خطا داد، ادامه ندهید.

<div dir="ltr">

```bash
sudo apt-get update &&
sudo apt-get install -y ca-certificates curl openssl tar unzip &&
workdir=$(mktemp -d) &&
cd "$workdir" &&
curl -fL --proto '=https' --proto-redir '=https' -o ZharTunnel.zip \
  'https://github.com/amirjrha/ZharTunnel/releases/download/v1.0.0-rc.3/ZharTunnel.zip' &&
echo '03e470d8c5790dd19a74538e3ed198c33ec508734fb8e5bd78b304941310bebd  ZharTunnel.zip' | sha256sum -c - &&
unzip -q ZharTunnel.zip &&
cd ZharTunnel
```

</div>

### ۲. نصب پنل روی سرور ورودی

<div dir="ltr">

```bash
bash install.sh panel --check &&
sudo bash install.sh panel &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

</div>

- در **Public HTTPS origin** نشانی کامل مثل `https://panel.example.org` را بدون اسلش پایانی وارد کنید.
- در **Hub DNS name / IPv4** نام دامنه یا IPv4 سرور پنل را وارد کنید که Agent مستقیماً به آن دسترسی دارد. پیشوند `https://` و پورت را ننویسید.
- برای `admin` یک گذرواژه یکتا با طول ۱۴ تا ۲۵۶ بایت انتخاب و تکرار کنید. هنگام تایپ چیزی نمایش داده نمی‌شود.

دستور `engines` موتورهای Rathole و Backhaul را دریافت می‌کند، صحت فایل‌ها را می‌سنجد و سرویس را دوباره راه می‌اندازد. در پایان باید `active` ببینید.

### ۳. فعال‌سازی HTTPS روی سرور پنل

فقط اگر سرور تازه است و هیچ وب‌سروری روی پورت‌های ۸۰ و ۴۴۳ ندارید، مقدار `DOMAIN` را عوض کنید و دستور زیر را در همان پوشه اجرا کنید. دامنه باید دقیقاً با دامنه مرحله قبل یکسان باشد. این دستور از تنظیمات پیش‌فرض Caddy نسخه پشتیبان می‌گیرد و آن را جایگزین می‌کند.

<div dir="ltr">

```bash
DOMAIN=panel.example.org
sudo grep -Fxq "ZT_URL=https://$DOMAIN" /etc/zhartunnel/service.env &&
sudo apt-get install -y caddy &&
sed "s/panel\.example\.org/$DOMAIN/g" Caddyfile.example > Caddyfile.zt &&
sudo caddy validate --config "$PWD/Caddyfile.zt" --adapter caddyfile &&
sudo cp -a /etc/caddy/Caddyfile /etc/caddy/Caddyfile.before-zhartunnel &&
sudo install -m 644 Caddyfile.zt /etc/caddy/Caddyfile &&
sudo systemctl enable --now caddy &&
sudo systemctl reload caddy
```

</div>

اگر از قبل وب‌سرور دارید، دستور بالا را رد کنید. طبق [نمونه تنظیمات](../Caddyfile.example) کل دامنه را به `127.0.0.1:8844` هدایت کنید و هدر `X-Real-IP` را در پراکسی با IP واقعی مبدأ بازنویسی کنید. با حساب `admin` وارد پنل شوید و تأیید دومرحله‌ای را در **Settings** فعال کنید.

### ۴. اتصال سرور دوم

در پنجره **Agent**، دامنه را عوض و اتصال را بررسی کنید. پس از پاسخ موفق HTTPS و پیام `Verified` به پنل برگردید.

<div dir="ltr">

```bash
curl -fsS -o /dev/null -w 'HTTP %{http_code}\n' https://panel.example.org/ &&
bash install.sh agent --check
```

</div>

در **Servers** روی **Add server** بزنید. نام سرور را وارد کنید، **Enabled** را روشن نگه دارید و **Create enrollment** را بزنید. توکن یک‌بارمصرف است و ده دقیقه اعتبار دارد.

در سرور دوم دستور زیر را اجرا کنید. ابتدا همان نشانی HTTPS پنل و سپس توکن را وارد کنید. در بخش **Servers** باید وضعیت **Online** را ببینید.

<div dir="ltr">

```bash
sudo bash install.sh agent &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

</div>

### ۵. ساخت و آزمایش اولین تونل

1. فرض کنید سرویس مقصد روی `127.0.0.1:9000` سرور دوم فعال است. در **New tunnel** نام تونل را بنویسید، سرور را انتخاب کنید و **Continue** را بزنید. برای Rathole Noise گزینه **Recommended** را نگه دارید.
2. یک پورت کنترل جدا، مثلاً `30000`، انتخاب کنید. در **Port mappings** بنویسید ‎`8080 -> 9000`‎. در این مثال کاربر به پورت ۸۰۸۰ سرور پنل وصل می‌شود.
3. قبل از فعال‌کردن **Listen on all IPv4 interfaces**، در فایروال سرور پنل دسترسی به پورت کنترل را به IP سرور دوم و پورت سرویس را به کاربران مجاز محدود کنید. سپس برای اتصال دو سرور، این گزینه را فعال کنید. در حالت پیش‌فرض فقط از روی خود سرور می‌توان وصل شد.
4. پس از بررسی پورت‌ها در **Review** روی **Deploy** بزنید. از یک دستگاه مجاز به سرویس واقعی وصل شوید و پاسخ آن را بررسی کنید.

برای انتخاب Backhaul TCPMux به **Advanced** بروید. TCPMux ساده را فقط روی شبکه مورد اعتماد استفاده کنید.

**اگر اتصال برقرار نشد**، روی هر دو سرور `sudo zhartunnel logs` را اجرا کنید. اگر توکن منقضی شده، در پنل **New enrollment** را انتخاب کنید و روی Agent نصب‌شده `sudo zhartunnel enroll` را اجرا کنید. توکن، گذرواژه و کلیدها را منتشر نکنید.

[بازگشت به بالا](#zhartunnel)

</div>

---

## English

Use ZharTunnel to forward TCP ports between servers and monitor traffic. Install the **panel** on the server that accepts client connections and the **agent** on the server running the destination service.

### 1. Prepare both servers

Start with two separate Ubuntu 24.04 servers running systemd. Use an account with sudo privileges. Open one SSH session per server and keep both sessions open. For an existing installation, read [Backup and upgrade](../README.md#backup-and-upgrade) first.

Replace `panel.example.org` throughout this guide. Point its A record to the panel server's IPv4 address. Add an AAAA record only if IPv6 works. For automatic HTTPS with Caddy, allow inbound TCP ports 80 and 443. Keep port 8844 private.

Run this block **on both servers**. Expect `ZharTunnel.zip: OK`. Once extraction completes, the shell will be in the installation directory. Stop if verification fails.

```bash
sudo apt-get update &&
sudo apt-get install -y ca-certificates curl openssl tar unzip &&
workdir=$(mktemp -d) &&
cd "$workdir" &&
curl -fL --proto '=https' --proto-redir '=https' -o ZharTunnel.zip \
  'https://github.com/amirjrha/ZharTunnel/releases/download/v1.0.0-rc.3/ZharTunnel.zip' &&
echo '03e470d8c5790dd19a74538e3ed198c33ec508734fb8e5bd78b304941310bebd  ZharTunnel.zip' | sha256sum -c - &&
unzip -q ZharTunnel.zip &&
cd ZharTunnel
```

### 2. Install the panel on the entry server

```bash
bash install.sh panel --check &&
sudo bash install.sh panel &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

- **Public HTTPS origin** — Enter the full address, such as `https://panel.example.org`, without a trailing slash.
- **Hub DNS name / IPv4** — Enter the panel server's hostname or IPv4 address that the agent can reach directly. Omit the scheme and port.
- **Initial admin password** — Choose a unique password of 14–256 bytes and enter it twice. Input is hidden.

The `engines` command downloads Rathole and Backhaul, verifies their checksums and restarts the service. The final command should print `active`.

### 3. Set up HTTPS on the panel server

Use this block **only on a fresh host** with no web server using ports 80 or 443. Set `DOMAIN` to the same hostname used in step 2 and run this in the same directory. It backs up and replaces the default Caddy configuration.

```bash
DOMAIN=panel.example.org
sudo grep -Fxq "ZT_URL=https://$DOMAIN" /etc/zhartunnel/service.env &&
sudo apt-get install -y caddy &&
sed "s/panel\.example\.org/$DOMAIN/g" Caddyfile.example > Caddyfile.zt &&
sudo caddy validate --config "$PWD/Caddyfile.zt" --adapter caddyfile &&
sudo cp -a /etc/caddy/Caddyfile /etc/caddy/Caddyfile.before-zhartunnel &&
sudo install -m 644 Caddyfile.zt /etc/caddy/Caddyfile &&
sudo systemctl enable --now caddy &&
sudo systemctl reload caddy
```

If you already use a reverse proxy, skip the block above. Follow the [example configuration](../Caddyfile.example) to forward the entire site to `127.0.0.1:8844` and overwrite `X-Real-IP` with the actual client address at the proxy. Sign in as `admin` and enable two-factor authentication in **Settings**.

### 4. Connect the agent

In the **agent** terminal, replace the example hostname and run the checks below. After a successful HTTPS response and a `Verified` message, return to the panel.

```bash
curl -fsS -o /dev/null -w 'HTTP %{http_code}\n' https://panel.example.org/ &&
bash install.sh agent --check
```

Open **Servers → Add server**, enter a name, leave **Enabled** selected and choose **Create enrollment**. The token works once and expires in ten minutes.

Run the following block on the agent server. Enter the same HTTPS origin, then paste the token at the hidden prompt. Look for **Online** in **Servers**.

```bash
sudo bash install.sh agent &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

### 5. Deploy and test a tunnel

1. For this example, the agent runs a service at `127.0.0.1:9000`. Open **New tunnel**, name the tunnel, select the agent and click **Continue**. Keep **Recommended** for Rathole Noise.
2. Pick a separate control port, such as `30000`. Enter `8080 -> 9000` under **Port mappings**. Clients connect to port 8080 on the panel server.
3. Before enabling **Listen on all IPv4 interfaces**, restrict the control port to the agent's IP and the service port to authorized clients in the panel server's firewall. Then enable the option for this two-server setup. It affects both port types. The default binds only to loopback.
4. Select **Review**, confirm the ports and choose **Deploy**. From an authorized client, connect to the service and verify its response.

To use Backhaul TCPMux, choose **Advanced**. Use plain TCPMux only on trusted networks.

**Connection issues** — Run `sudo zhartunnel logs` on both hosts. If the token expired, choose **New enrollment** and run `sudo zhartunnel enroll` on the installed agent. Keep tokens, passwords and private keys out of public reports.

[Back to top](#zhartunnel)

---

## Русский

ZharTunnel позволяет перенаправлять TCP-порты между серверами и отслеживать трафик. Установите **панель** на сервере, который принимает подключения клиентов, а **агент** — на сервере, где работает целевой сервис.

### 1. Подготовка обоих серверов

Понадобятся два отдельных сервера с Ubuntu 24.04, systemd и правами sudo. Откройте сеанс SSH на каждом сервере и оставьте оба окна открытыми до конца установки. Если ZharTunnel уже установлен, сначала прочитайте [раздел о резервном копировании и обновлении](../README.md#backup-and-upgrade).

Вместо `panel.example.org` везде укажите свой домен. Создайте для него A-запись с IPv4-адресом сервера панели. Добавляйте AAAA-запись только при рабочем IPv6. Для автоматической настройки HTTPS через Caddy разрешите входящие TCP-подключения на порты 80 и 443. Закройте внешний доступ к порту 8844.

Выполните команды **на обоих серверах**. При успешной проверке появится `ZharTunnel.zip: OK`. После распаковки вы окажетесь в каталоге установки. Если проверка завершилась ошибкой, остановитесь.

```bash
sudo apt-get update &&
sudo apt-get install -y ca-certificates curl openssl tar unzip &&
workdir=$(mktemp -d) &&
cd "$workdir" &&
curl -fL --proto '=https' --proto-redir '=https' -o ZharTunnel.zip \
  'https://github.com/amirjrha/ZharTunnel/releases/download/v1.0.0-rc.3/ZharTunnel.zip' &&
echo '03e470d8c5790dd19a74538e3ed198c33ec508734fb8e5bd78b304941310bebd  ZharTunnel.zip' | sha256sum -c - &&
unzip -q ZharTunnel.zip &&
cd ZharTunnel
```

### 2. Установка панели на входном сервере

```bash
bash install.sh panel --check &&
sudo bash install.sh panel &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

- **Public HTTPS origin** — полный адрес панели, например `https://panel.example.org`, без косой черты в конце.
- **Hub DNS name / IPv4** — доменное имя или IPv4-адрес сервера панели, по которому агент может подключиться напрямую. Укажите только адрес без протокола и порта.
- **Initial admin password** — дважды введите уникальный пароль длиной от 14 до 256 байт. Ввод скрыт.

Команда `engines` скачивает Rathole и Backhaul, проверяет контрольные суммы и перезапускает службу. Последняя команда должна вывести `active`.

### 3. Настройка HTTPS на сервере панели

Эти команды подходят **только для нового сервера**, на котором порты 80 и 443 не заняты веб-сервером. Укажите в `DOMAIN` то же доменное имя, что и на шаге 2, и выполните команды в том же каталоге. Они сохранят копию стандартной конфигурации Caddy и заменят её новой.

```bash
DOMAIN=panel.example.org
sudo grep -Fxq "ZT_URL=https://$DOMAIN" /etc/zhartunnel/service.env &&
sudo apt-get install -y caddy &&
sed "s/panel\.example\.org/$DOMAIN/g" Caddyfile.example > Caddyfile.zt &&
sudo caddy validate --config "$PWD/Caddyfile.zt" --adapter caddyfile &&
sudo cp -a /etc/caddy/Caddyfile /etc/caddy/Caddyfile.before-zhartunnel &&
sudo install -m 644 Caddyfile.zt /etc/caddy/Caddyfile &&
sudo systemctl enable --now caddy &&
sudo systemctl reload caddy
```

Если обратный прокси уже настроен, пропустите блок выше. По [примеру конфигурации](../Caddyfile.example) направьте все запросы к этому домену на `127.0.0.1:8844`. Прокси должен перезаписывать заголовок `X-Real-IP`, указывая фактический IP-адрес клиента. Войдите в панель под именем `admin` и включите двухфакторную аутентификацию в **Settings**.

### 4. Подключение агента

В окне SSH **на сервере агента** замените доменное имя и выполните проверку. После успешного ответа по HTTPS и сообщения `Verified` вернитесь в панель.

```bash
curl -fsS -o /dev/null -w 'HTTP %{http_code}\n' https://panel.example.org/ &&
bash install.sh agent --check
```

Откройте **Servers → Add server**, укажите имя, оставьте флажок **Enabled** и нажмите **Create enrollment**. Одноразовый токен действует десять минут.

Выполните следующие команды на сервере агента. Укажите тот же HTTPS-адрес панели, затем вставьте токен. Ввод токена скрыт. В разделе **Servers** должен появиться статус **Online**.

```bash
sudo bash install.sh agent &&
sudo zhartunnel engines &&
sudo systemctl is-active zhartunnel
```

### 5. Создание и проверка туннеля

1. В этом примере целевой сервис на сервере агента доступен по адресу `127.0.0.1:9000`. Нажмите **New tunnel**, задайте имя туннеля, выберите агента и нажмите **Continue**. Оставьте режим **Recommended** для Rathole Noise.
2. Укажите отдельный порт управления, например `30000`. В поле **Port mappings** введите `8080 -> 9000`. Клиенты будут подключаться к порту 8080 на сервере панели.
3. Перед включением **Listen on all IPv4 interfaces** настройте межсетевой экран сервера панели. Разрешите доступ к порту управления только с IP-адреса агента, а к порту сервиса — только доверенным клиентам. Затем включите эту опцию для связи между серверами. Она действует на оба типа портов. По умолчанию подключения возможны только с этого же сервера.
4. Нажмите **Review**, проверьте порты и выберите **Deploy**. Подключитесь с разрешённого клиентского устройства и проверьте ответ сервиса.

Для Backhaul TCPMux выберите **Advanced**. Используйте TCPMux без шифрования только в доверенной сети.

**Если подключение не удалось**, выполните `sudo zhartunnel logs` на обоих серверах. Если срок действия токена истёк, выберите **New enrollment** и выполните `sudo zhartunnel enroll` на сервере с установленным агентом. Не публикуйте токены, пароли и закрытые ключи.

[Наверх](#zhartunnel)

---

<p align="center">
  <a href="../TEST_REPORT.md">Test report</a> &nbsp; · &nbsp;
  <a href="../THIRD_PARTY_NOTICES.md">Third-party notices</a> &nbsp; · &nbsp;
  <a href="https://caddyserver.com/docs/automatic-https">Caddy HTTPS</a>
</p>
<p align="center">Designed and developed by <strong>AmirJrh</strong> &nbsp; · &nbsp; ZharNet</p>
