import Foundation

extension AppLanguage {
    // Newline-delimited UTF-8 localization tables (one key list and one value block per language).
    static let strings: [String: [String: String]] = {
        let keys = rawKeys.split(separator: "\n").map(String.init)
        var result: [String: [String: String]] = [:]
        result.reserveCapacity(rawTables.count)
        for (code, block) in rawTables {
            let values = block.split(separator: "\n")
            var table: [String: String] = [:]
            table.reserveCapacity(keys.count + (code == "en" ? englishOnlyStrings.count : 0))
            for (key, value) in zip(keys, values) {
                table[key] = String(value)
            }
            if code == "en" {
                for (key, value) in englishOnlyStrings {
                    table[key] = value
                }
            }
            result[code] = table
        }
        return result
    }()

    // English-only technical/backend errors (AppLanguage.t falls back to "en" automatically).
    private static let englishOnlyStrings: [String: String] = [
        "direct.noInterface": "No active network connection",
        "devices.errorTitle": "Could not load devices",

        "alert.openFailed": "Could not open {name}",
        "alert.checkTailscale": "Check that both devices are connected to Tailscale.",
        "ai.directFailed": "Direct network couldn’t start on this port.",
        "ai.tailscaleFailed": "Tailscale connection hit an unexpected issue.",
        "tailscale.tunRequired": "Tailscale requires TUN mode (userspace unsupported).",
        "ai.updateFailed": "Couldn’t complete the update.",
    ]

    private static let rawKeys = """
    menu.local
    menu.connected
    menu.looking
    menu.noPeers
    menu.controlling
    menu.unavailable
    menu.open
    menu.exitVirtual
    menu.connectTailscale
    menu.quit
    status.connected
    status.ready
    status.setupNeeded
    status.offline
    perm.title
    perm.screenName
    perm.screenDesc
    perm.accessibilityName
    perm.accessibilityDesc
    perm.grant
    perm.granted
    share.title
    share.scanOrCopy
    share.connecting
    share.copied
    share.copyLink
    tailscale.httpsRequired
    tailscale.openConsole
    direct.title
    direct.active
    direct.inactive
    direct.rotateHelp
    direct.portTooltip
    direct.portTitle
    direct.portApply
    direct.portHint
    direct.portInvalid
    devices.title
    devices.looking
    devices.emptyTitle
    devices.emptySub
    devices.controlling
    devices.online
    devices.offline
    devices.connect
    devices.connected
    devices.show
    footer.remoteUnlock
    footer.remoteUnlockHelp
    footer.privacy
    footer.privacyHelp
    footer.autoLock
    footer.autoLockHelp
    footer.launchAtLogin
    ai.copy
    ai.copied
    devices.wake
    devices.wakeSentVia
    devices.wakeNoRelay
    devices.wakeFailed
    time.justNow
    time.minAgo
    time.hourAgo
    time.dayAgo
    headless.section
    headless.title
    headless.toggle
    headless.resolution
    headless.help
    headless.on
    headless.working
    """

    private static let rawTables: [(String, String)] = [
        ("en", """
        TailRemote · Local
        TailRemote · {count} connected
        Looking for desktops…
        No other TailRemote desktops online
        {name} · Controlling this Mac
        {name} · Unavailable
        Open TailRemote…
        Exit Virtual Display Mode
        Connect to Tailscale

        Quit TailRemote
        {count} connected
        Ready
        Setup needed
        Offline
        macOS permissions needed
        Screen Recording
        View this Mac’s screen
        Accessibility
        Control mouse and keyboard
        Grant
        Granted
        Share This Mac
        Scan with your phone, or copy the link
        Connecting to Tailscale…
        Copied
        Copy Link
        Enable HTTPS Certificates in Tailscale Admin
        Open Console
        Direct Network
        All interfaces active · choose an address to share
        Also allow Wi-Fi, EasyTier, NetBird, or WireGuard
        Reset access token and sign out existing browsers
        Click to change port
        Direct Network Port
        Apply
        1024-65535 (excluding 7443 and 17581)
        Enter a port between 1024 and 65535 (not 7443 or 17581).
        My Devices
        Looking for your other Macs…
        No other devices yet
        Open TailRemote on another Mac to connect in one click, or scan the QR code above from your phone.
        Controlling this Mac
        Online
        Offline
        Connect
        Connected
        Show
        Remote unlock
        Allow typing your password remotely on the macOS Lock Screen
        Privacy
        Darken this Mac’s local screen while a remote viewer is connected. The remote view is unaffected.
        Auto-lock
        Lock this Mac immediately when the last remote-control session ends.
        Launch at login

        Copy for AI
        Copied · Paste to AI
        Wake
        Wake packet sent via {host}
        No LAN relay
        Wake failed
        just now
        {n}m ago
        {n}h ago
        {n}d ago
        Display mode
        Virtual main display
        Use virtual display as main display
        Resolution
        Creates a virtual display and makes it the main display. Turn off this monitor and keep using this Mac remotely.
        Virtual display is now the main display. You can turn off this monitor; remote connections open it automatically.
        Switching display…
        """),
        ("zh-Hans", """
        TailRemote · 仅本地
        TailRemote · {count} 个已连接
        正在查找设备…
        暂无其他在线 TailRemote 设备
        {name} · 正在控制此 Mac
        {name} · 不可用
        打开 TailRemote…
        退出虚拟屏幕模式
        连接 Tailscale

        退出 TailRemote
        {count} 个已连接
        就绪
        待授权
        离线
        需要 macOS 权限
        屏幕录制
        查看此 Mac 的屏幕画面
        辅助功能
        远程控制鼠标与键盘
        去授权
        已授权
        共享此 Mac
        用手机扫码，或复制链接
        正在连接 Tailscale…
        已复制
        复制链接
        请在 Tailscale 控制台开启 HTTPS 证书
        打开控制台
        直连网络
        所有网卡已启用 · 选择要分享的地址
        同时支持 Wi-Fi、EasyTier、NetBird 或 WireGuard
        重置访问令牌并注销已登录的浏览器
        点击修改端口
        直连网络端口
        应用
        1024-65535（不含 7443 与 17581）
        请输入 1024 至 65535 之间的端口（不能为 7443 或 17581）。
        我的设备
        正在查找其他设备…
        暂无其他设备
        在另一台电脑打开 TailRemote 即可一键连接，或用手机扫描上方二维码。
        正在控制此 Mac
        在线
        离线
        连接
        已连接
        切换
        远程解锁
        允许在 macOS 锁屏界面远程输入密码
        防窥
        远端连接时遮挡本机屏幕（本机黑屏）；远端画面不受影响。
        自动锁屏
        最后一个远程控制会话结束后立即锁定本机屏幕。
        开机自启

        复制给 AI 排错
        已复制 · 粘贴给 AI
        唤醒
        已通过 {host} 发送唤醒包
        无同网段中继
        唤醒失败
        刚刚
        {n} 分钟前
        {n} 小时前
        {n} 天前
        显示模式
        虚拟主显示器
        将虚拟显示器设为主显示器
        分辨率
        创建虚拟显示器并设为主显示器。关闭本机显示器后，仍可通过远端继续使用。
        虚拟显示器已设为主显示器。现在可以关闭本机显示器电源，远端连入会自动采集它。
        正在切换显示…
        """),
        ("zh-Hant", """
        TailRemote · 僅本機
        TailRemote · {count} 個已連線
        正在搜尋裝置…
        目前無其他線上 TailRemote 裝置
        {name} · 正在控制此 Mac
        {name} · 無法使用
        開啟 TailRemote…
        結束虛擬螢幕模式
        連線至 Tailscale

        結束 TailRemote
        {count} 個已連線
        就緒
        待授權
        離線
        需要 macOS 權限
        螢幕錄製
        檢視此 Mac 的螢幕畫面
        輔助使用
        遠端控制滑鼠與鍵盤
        前往授權
        已授權
        分享此 Mac
        用手機掃碼，或複製連結
        正在連線至 Tailscale…
        已複製
        複製連結
        請在 Tailscale 控制台開啟 HTTPS 憑證
        開啟控制台
        直連網路
        所有介面已啟用 · 選擇要分享的位址
        同時支援 Wi-Fi、EasyTier、NetBird 或 WireGuard
        重設存取權杖並登出現有瀏覽器
        點擊變更連接埠
        直連網路連接埠
        套用
        1024-65535（不含 7443 與 17581）
        請輸入 1024 至 65535 之間的連接埠（不可為 7443 或 17581）。
        我的裝置
        正在搜尋其他裝置…
        尚無其他裝置
        在另一台電腦開啟 TailRemote 即可一鍵連線，或用手機掃描上方 QR 碼。
        正在控制此 Mac
        線上
        離線
        連線
        已連線
        切換
        遠端解鎖
        允許在 macOS 鎖定畫面遠端輸入密碼
        防窺
        遠端連線時遮擋本機螢幕（本機黑屏）；遠端畫面不受影響。
        自動鎖屏
        最後一個遠端控制工作階段結束後立即鎖定本機螢幕。
        登入時啟動

        複製給 AI 排錯
        已複製 · 貼給 AI
        喚醒
        已透過 {host} 傳送喚醒封包
        無同網段中繼
        喚醒失敗
        剛剛
        {n} 分鐘前
        {n} 小時前
        {n} 天前
        顯示模式
        虛擬主顯示器
        將虛擬顯示器設為主顯示器
        解析度
        建立虛擬顯示器並設為主顯示器。關閉本機顯示器後，仍可透過遠端繼續使用。
        虛擬顯示器已設為主顯示器。現在可以關閉本機顯示器電源，遠端連入會自動擷取它。
        正在切換顯示…
        """),
        ("ja", """
        TailRemote · ローカル
        TailRemote · {count} 件接続中
        デバイスを検索中…
        他にオンラインの TailRemote デバイスはありません
        {name} · この Mac を操作中
        {name} · 利用不可
        TailRemote を開く…
        仮想ディスプレイモードを終了
        Tailscale に接続

        TailRemote を終了
        {count} 件接続中
        準備完了
        設定が必要
        オフライン
        macOS の権限が必要です
        画面収録
        この Mac の画面を表示
        アクセシビリティ
        マウスとキーボードを操作
        許可
        許可済み
        この Mac を共有
        スマホでスキャンするか、リンクをコピー
        Tailscale に接続中…
        コピー済み
        リンクをコピー
        Tailscale 管理画面で HTTPS 証明書を有効にしてください
        管理画面を開く
        ダイレクト接続
        全インターフェース有効 · 共有するアドレスを選択
        Wi-Fi、EasyTier、NetBird、WireGuard にも対応
        アクセストークンをリセットし既存ブラウザを切断
        クリックしてポートを変更
        ダイレクトネットワークポート
        適用
        1024-65535（7443 と 17581 を除く）
        1024〜65535 のポートを入力してください（7443・17581 は不可）。
        マイデバイス
        他のデバイスを検索中…
        他のデバイスがまだありません
        別の Mac で TailRemote を開いてワンクリック接続するか、上の QR コードをスキャンしてください。
        この Mac を操作中
        オンライン
        オフライン
        接続
        接続済み
        表示
        リモートロック解除
        macOS のロック画面でリモートからパスワード入力を許可
        プライバシー
        リモート接続中にこの Mac のローカル画面を暗く覆います。リモート画面には影響しません。
        自動ロック
        最後のリモート操作セッションが終了したら、この Mac を即座にロックします。
        ログイン時に起動

        AI にコピーして診断
        コピー済み · AI に貼り付け
        スリープ解除
        {host} 経由でウェイクパケットを送信しました
        同一LANに中継なし
        ウェイク失敗
        たった今
        {n}分前
        {n}時間前
        {n}日前
        ディスプレイモード
        仮想メインディスプレイ
        仮想ディスプレイをメインディスプレイとして使用
        解像度
        仮想ディスプレイを作成し、メインディスプレイに設定します。このディスプレイをオフにしても、リモートでこの Mac を使い続けられます。
        仮想ディスプレイがメインディスプレイになりました。ディスプレイの電源をオフにできます。リモート接続は自動的にこの画面を表示します。
        ディスプレイを切り替えています…
        """),
        ("ko", """
        TailRemote · 로컬
        TailRemote · {count}개 연결됨
        데스크톱 검색 중…
        온라인 상태인 다른 TailRemote 기기가 없습니다
        {name} · 이 Mac 제어 중
        {name} · 사용 불가
        TailRemote 열기…
        가상 디스플레이 모드 종료
        Tailscale 연결

        TailRemote 종료
        {count}개 연결됨
        준비됨
        설정 필요
        오프라인
        macOS 권한 필요
        화면 기록
        이 Mac 화면 보기
        손쉬운 사용
        마우스 및 키보드 제어
        허용
        허용됨
        이 Mac 공유
        휴대폰으로 스캔하거나 링크 복사
        Tailscale에 연결 중…
        복사됨
        링크 복사
        Tailscale 관리 콘솔에서 HTTPS 인증서를 활성화하세요
        콘솔 열기
        직접 네트워크
        모든 인터페이스 활성 · 공유할 주소 선택
        Wi-Fi, EasyTier, NetBird 또는 WireGuard 허용
        액세스 토큰 재설정 및 기존 브라우저 로그아웃
        클릭하여 포트 변경
        직접 네트워크 포트
        적용
        1024-65535 (7443, 17581 제외)
        1024~65535 사이의 포트를 입력하세요 (7443, 17581 제외).
        내 기기
        다른 Mac 검색 중…
        다른 기기가 아직 없습니다
        다른 Mac에서 TailRemote를 열어 원클릭으로 연결하거나 위 QR 코드를 스캔하세요.
        이 Mac 제어 중
        온라인
        오프라인
        연결
        연결됨
        전환
        원격 잠금 해제
        macOS 잠금 화면에서 원격으로 암호 입력 허용
        프라이버시
        원격 연결 중 이 Mac의 로컬 화면을 가립니다. 원격 화면에는 영향을 주지 않습니다.
        자동 잠금
        마지막 원격 제어 세션이 끝나면 이 Mac을 즉시 잠급니다.
        로그인 시 실행

        AI에 복사하여 해결
        복사됨 · AI에 붙여넣기
        깨우기
        {host}을(를) 통해 깨우기 패킷을 보냈습니다
        같은 LAN 릴레이 없음
        깨우기 실패
        방금 전
        {n}분 전
        {n}시간 전
        {n}일 전
        디스플레이 모드
        가상 주 디스플레이
        가상 디스플레이를 주 디스플레이로 사용
        해상도
        가상 디스플레이를 만들고 주 디스플레이로 설정합니다. 이 디스플레이를 끄고도 이 Mac을 원격으로 계속 사용할 수 있습니다.
        가상 디스플레이가 주 디스플레이로 설정되었습니다. 이제 디스플레이 전원을 끌 수 있으며, 원격 연결 시 자동으로 이 화면을 표시합니다.
        디스플레이 전환 중…
        """),
        ("de", """
        TailRemote · Lokal
        TailRemote · {count} verbunden
        Suche Desktops…
        Keine weiteren TailRemote-Geräte online
        {name} · Steuert diesen Mac
        {name} · Nicht verfügbar
        TailRemote öffnen…
        Virtuellen Anzeigemodus beenden
        Mit Tailscale verbinden

        TailRemote beenden
        {count} verbunden
        Bereit
        Einrichtung
        Offline
        macOS-Berechtigungen erforderlich
        Bildschirmaufnahme
        Bildschirm anzeigen
        Bedienungshilfen
        Maus & Tastatur steuern
        Erlauben
        Erlaubt
        Diesen Mac teilen
        Mit dem Handy scannen oder Link kopieren
        Verbinde mit Tailscale…
        Kopiert
        Link kopieren
        HTTPS-Zertifikate in der Tailscale-Konsole aktivieren
        Konsole öffnen
        Direktnetzwerk
        Alle Schnittstellen aktiv · Adresse zum Teilen wählen
        Auch WLAN, EasyTier, NetBird oder WireGuard zulassen
        Zugriffstoken zurücksetzen und aktive Browser abmelden
        Klicken zum Ändern des Ports
        Direct-Network-Port
        Anwenden
        1024-65535 (ohne 7443 und 17581)
        Gib einen Port zwischen 1024 und 65535 ein (nicht 7443 oder 17581).
        Meine Geräte
        Suche nach anderen Macs…
        Noch keine anderen Geräte
        Öffnen Sie TailRemote auf einem anderen Mac oder scannen Sie den QR-Code oben.
        Steuert diesen Mac
        Online
        Offline
        Verbinden
        Verbunden
        Anzeigen
        Fernentsperrung
        Passworteingabe auf dem macOS-Sperrbildschirm erlauben
        Privatsphäre
        Blendet den lokalen Bildschirm dieses Mac während einer Remoteverbindung ab. Die Remote-Ansicht bleibt unverändert.
        Automatisch sperren
        Sperrt diesen Mac sofort, wenn die letzte Remote-Steuerungssitzung endet.
        Beim Start öffnen

        Für KI kopieren
        Kopiert · In KI einfügen
        Aufwecken
        Wake-Paket über {host} gesendet
        Kein LAN-Relay
        Aufwecken fehlgeschlagen
        gerade eben
        vor {n} Min.
        vor {n} Std.
        vor {n} T.
        Anzeigemodus
        Virtueller Hauptbildschirm
        Virtuellen Bildschirm als Hauptbildschirm verwenden
        Auflösung
        Erstellt einen virtuellen Bildschirm und macht ihn zum Hauptbildschirm. Schalte diesen Monitor aus und nutze diesen Mac weiter per Fernzugriff.
        Der virtuelle Bildschirm ist jetzt der Hauptbildschirm. Du kannst diesen Monitor ausschalten; Remoteverbindungen öffnen ihn automatisch.
        Bildschirm wird umgeschaltet…
        """),
        ("fr", """
        TailRemote · Local
        TailRemote · {count} connecté(s)
        Recherche d’appareils…
        Aucun autre appareil TailRemote en ligne
        {name} · Contrôle ce Mac
        {name} · Indisponible
        Ouvrir TailRemote…
        Quitter le mode écran virtuel
        Se connecter à Tailscale

        Quitter TailRemote
        {count} connecté(s)
        Prêt
        Configuration
        Hors ligne
        Autorisations macOS requises
        Enregistrement d’écran
        Afficher l’écran de ce Mac
        Accessibilité
        Contrôler souris et clavier
        Autoriser
        Autorisé
        Partager ce Mac
        Scannez avec votre téléphone ou copiez le lien
        Connexion à Tailscale…
        Copié
        Copier le lien
        Activez les certificats HTTPS dans la console Tailscale
        Ouvrir la console
        Réseau direct
        Toutes les interfaces actives · choisissez une adresse
        Autoriser aussi Wi-Fi, EasyTier, NetBird ou WireGuard
        Réinitialiser le jeton et déconnecter les navigateurs
        Cliquer pour modifier le port
        Port du réseau direct
        Appliquer
        1024-65535 (hors 7443 et 17581)
        Saisissez un port entre 1024 et 65535 (hors 7443 et 17581).
        Mes appareils
        Recherche d’autres Mac…
        Aucun autre appareil
        Ouvrez TailRemote sur un autre Mac ou scannez le QR code ci-dessus.
        Contrôle ce Mac
        En ligne
        Hors ligne
        Connecter
        Connecté
        Afficher
        Déverrouillage distant
        Autoriser la saisie du mot de passe sur l’écran verrouillé
        Confidentialité
        Masque l’écran local de ce Mac pendant une connexion à distance. La vue distante n’est pas affectée.
        Verrouillage auto
        Verrouille immédiatement ce Mac lorsque la dernière session de contrôle à distance se termine.
        Ouvrir au démarrage

        Copier pour l’IA
        Copié · Coller dans l’IA
        Réveiller
        Paquet d’éveil envoyé via {host}
        Aucun relais LAN
        Échec du réveil
        à l’instant
        il y a {n} min
        il y a {n} h
        il y a {n} j
        Mode d’affichage
        Écran principal virtuel
        Utiliser l’écran virtuel comme écran principal
        Résolution
        Crée un écran virtuel et le définit comme écran principal. Éteignez cet écran et continuez à utiliser ce Mac à distance.
        L’écran virtuel est maintenant l’écran principal. Vous pouvez éteindre cet écran ; les connexions à distance l’ouvrent automatiquement.
        Changement d’écran…
        """),
        ("es", """
        TailRemote · Local
        TailRemote · {count} conectado(s)
        Buscando equipos…
        No hay otros equipos TailRemote en línea
        {name} · Controlando este Mac
        {name} · No disponible
        Abrir TailRemote…
        Salir del modo de pantalla virtual
        Conectar a Tailscale

        Salir de TailRemote
        {count} conectado(s)
        Listo
        Configuración
        Sin conexión
        Se requieren permisos de macOS
        Grabación de pantalla
        Ver la pantalla de este Mac
        Accesibilidad
        Controlar ratón y teclado
        Permitir
        Permitido
        Compartir este Mac
        Escanea con tu teléfono o copia el enlace
        Conectando a Tailscale…
        Copiado
        Copiar enlace
        Activa los certificados HTTPS en la consola de Tailscale
        Abrir consola
        Red directa
        Todas las interfaces activas · elige una dirección
        Permitir también Wi-Fi, EasyTier, NetBird o WireGuard
        Restablecer token y cerrar sesiones activas
        Haz clic para cambiar el puerto
        Puerto de red directa
        Aplicar
        1024-65535 (excepto 7443 y 17581)
        Introduce un puerto entre 1024 y 65535 (no 7443 ni 17581).
        Mis dispositivos
        Buscando otros Mac…
        Aún no hay otros dispositivos
        Abre TailRemote en otro Mac o escanea el código QR de arriba con tu teléfono.
        Controlando este Mac
        En línea
        Sin conexión
        Conectar
        Conectado
        Mostrar
        Desbloqueo remoto
        Permitir escribir la contraseña en la pantalla bloqueada de macOS
        Privacidad
        Cubre la pantalla local de este Mac durante una conexión remota. La vista remota no se ve afectada.
        Bloqueo automático
        Bloquea este Mac inmediatamente cuando finaliza la última sesión de control remoto.
        Iniciar al encender

        Copiar para IA
        Copiado · Pegar en IA
        Despertar
        Paquete de activación enviado mediante {host}
        Sin relé LAN
        Error al despertar
        ahora mismo
        hace {n} min
        hace {n} h
        hace {n} d
        Modo de pantalla
        Pantalla principal virtual
        Usar la pantalla virtual como pantalla principal
        Resolución
        Crea una pantalla virtual y la convierte en la pantalla principal. Apaga este monitor y sigue usando este Mac en remoto.
        La pantalla virtual ya es la pantalla principal. Puedes apagar este monitor; las conexiones remotas la abrirán automáticamente.
        Cambiando de pantalla…
        """),
        ("pt", """
        TailRemote · Local
        TailRemote · {count} conectado(s)
        Procurando computadores…
        Nenhum outro computador TailRemote online
        {name} · Controlando este Mac
        {name} · Indisponível
        Abrir TailRemote…
        Sair do modo de tela virtual
        Conectar ao Tailscale

        Sair do TailRemote
        {count} conectado(s)
        Pronto
        Configurar
        Offline
        Permissões do macOS necessárias
        Gravação de Tela
        Ver a tela deste Mac
        Acessibilidade
        Controlar mouse e teclado
        Permitir
        Permitido
        Compartilhar este Mac
        Escaneie com seu celular ou copie o link
        Conectando ao Tailscale…
        Copiado
        Copiar link
        Ative os certificados HTTPS no console do Tailscale
        Abrir console
        Rede direta
        Todas as interfaces ativas · escolha um endereço
        Permitir também Wi-Fi, EasyTier, NetBird ou WireGuard
        Redefinir token de acesso e desconectar navegadores
        Clique para alterar a porta
        Porta de rede direta
        Aplicar
        1024-65535 (exceto 7443 e 17581)
        Digite uma porta entre 1024 e 65535 (não 7443 nem 17581).
        Meus dispositivos
        Procurando seus outros Macs…
        Nenhum outro dispositivo ainda
        Abra o TailRemote em outro Mac para conectar com um clique, ou escaneie o código QR acima.
        Controlando este Mac
        Online
        Offline
        Conectar
        Conectado
        Mostrar
        Desbloqueio remoto
        Permitir digitar sua senha na tela bloqueada do macOS
        Privacidade
        Escurece a tela local deste Mac durante uma conexão remota. A visualização remota não é afetada.
        Bloqueio automático
        Bloqueia este Mac imediatamente quando a última sessão de controle remoto termina.
        Iniciar com o sistema
        Copiar para IA
        Copiado · Colar na IA
        Acordar
        Pacote de ativação enviado via {host}
        Sem relé LAN
        Falha ao acordar
        agora
        há {n} min
        há {n} h
        há {n} d
        Modo de tela
        Tela principal virtual
        Usar a tela virtual como tela principal
        Resolução
        Cria uma tela virtual e a define como tela principal. Desligue este monitor e continue usando este Mac remotamente.
        A tela virtual agora é a tela principal. Você pode desligar este monitor; as conexões remotas abrem essa tela automaticamente.
        Trocando de tela…
        """),
    ]
}
