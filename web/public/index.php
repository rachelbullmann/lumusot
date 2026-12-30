<?php
declare(strict_types=1);

require_once __DIR__ . '/db.php';

$serverName = getenv('LUMUSOT_SERVER_NAME') ?: 'LumusOT';
$serverIp   = getenv('SERVER_IP') ?: '127.0.0.1';
$loginPort  = getenv('LOGIN_PORT') ?: '7171';
$gamePort   = getenv('GAME_PORT') ?: '7172';
$isOnline   = lumusot_server_online();

$message = null;
$error   = null;

$vocationLabels = [
    1 => 'Arquimago / Feiticeiro',
    2 => 'Curandeiro / Herbalista',
    3 => 'Sentinel / Atirador',
    4 => 'Guardião / Duelista',
];

try {
    $pdo = lumusot_db();

    if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['action'] ?? '') === 'register') {
        $accName  = trim((string)($_POST['account_name'] ?? ''));
        $email    = trim((string)($_POST['email'] ?? ''));
        $password = (string)($_POST['password'] ?? '');
        $charName = trim((string)($_POST['character_name'] ?? ''));
        $vocation = (int)($_POST['vocation'] ?? 1);
        $sex      = (int)($_POST['sex'] ?? 1);

        if (!preg_match('/^[a-zA-Z0-9_]{3,24}$/', $accName)) {
            $error = 'O login da conta deve ter entre 3 e 24 caracteres (letras, números ou _).';
        } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $error = 'Informe um e-mail válido.';
        } elseif (strlen($password) < 4) {
            $error = 'A senha deve ter pelo menos 4 caracteres.';
        } elseif (!preg_match('/^[a-zA-Z ]{3,24}$/', $charName)) {
            $error = 'O nome do personagem deve ter entre 3 e 24 letras.';
        } elseif (!isset($vocationLabels[$vocation])) {
            $error = 'Arquétipo inválido.';
        } else {
            $pdo->beginTransaction();
            $checkAcc = $pdo->prepare('SELECT id FROM accounts WHERE name = :n OR email = :e LIMIT 1');
            $checkAcc->execute([':n' => $accName, ':e' => $email]);
            if ($checkAcc->fetch()) {
                $pdo->rollBack();
                $error = 'Já existe uma conta com esse login ou e-mail.';
            } else {
                $checkChar = $pdo->prepare('SELECT id FROM players WHERE name = :c LIMIT 1');
                $checkChar->execute([':c' => $charName]);
                if ($checkChar->fetch()) {
                    $pdo->rollBack();
                    $error = 'Já existe um personagem com esse nome.';
                } else {
                    $insAcc = $pdo->prepare(
                        'INSERT INTO accounts (name, password, email, premdays, type, creation)
                         VALUES (:n, :p, :e, 30, 1, :c)'
                    );
                    $insAcc->execute([
                        ':n' => $accName,
                        ':p' => sha1($password),
                        ':e' => $email,
                        ':c' => time(),
                    ]);
                    $accId = (int)$pdo->lastInsertId();

                    $lookType = $sex === 1 ? 128 : 136;
                    $insPlayer = $pdo->prepare(
                        'INSERT INTO players
                         (name, group_id, account_id, level, vocation, health, healthmax, experience,
                          looktype, lookhead, lookbody, looklegs, lookfeet, maglevel, mana, manamax,
                          town_id, posx, posy, posz, conditions, cap, sex)
                         VALUES
                         (:name, 1, :aid, 8, :voc, 185, 185, 4200,
                          :lt, 78, 94, 114, 76, 1, 90, 90,
                          8, 32369, 32241, 7, "", 470, :sex)'
                    );
                    $insPlayer->execute([
                        ':name' => $charName,
                        ':aid'  => $accId,
                        ':voc'  => $vocation,
                        ':lt'   => $lookType,
                        ':sex'  => $sex,
                    ]);
                    $pdo->commit();
                    $message = "Conta '{$accName}' e personagem '{$charName}' criados com 30 dias VIP de teste! Você já pode entrar pelo OTClient.";
                }
            }
        }
    }

    $totalAccounts = (int)$pdo->query('SELECT COUNT(*) FROM accounts')->fetchColumn();
    $totalPlayers  = (int)$pdo->query('SELECT COUNT(*) FROM players WHERE deletion = 0')->fetchColumn();
    $onlinePlayers = (int)$pdo->query('SELECT COUNT(*) FROM players_online')->fetchColumn();
    $highscores    = $pdo->query(
        'SELECT name, level, vocation, experience FROM players WHERE deletion = 0 AND group_id < 4 ORDER BY level DESC, experience DESC LIMIT 8'
    )->fetchAll();
} catch (Throwable $e) {
    $error = 'Erro ao conectar no banco MariaDB: ' . $e->getMessage();
    $totalAccounts = $totalPlayers = $onlinePlayers = 0;
    $highscores = [];
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title><?= htmlspecialchars($serverName) ?> — Academia de Aethelgard</title>
  <style>
    :root {
      --bg: #0b0e17;
      --card: #131929;
      --border: #25304d;
      --text: #e8ecf5;
      --muted: #9aa7c2;
      --gold: #f2c94c;
      --solis: #d64550;
      --umbra: #27ae60;
      --aether: #3b82f6;
      --terra: #d97706;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif;
      background:
        linear-gradient(180deg, rgba(11, 14, 23, 0.72) 0%, rgba(11, 14, 23, 0.94) 55%, var(--bg) 100%),
        url('/assets/background.jpg') top center / cover no-repeat fixed;
      color: var(--text);
      line-height: 1.5;
      min-height: 100vh;
    }
    .container { max-width: 1100px; margin: 0 auto; padding: 28px 20px 60px; }
    header {
      display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center;
      gap: 16px; border-bottom: 1px solid var(--border); padding-bottom: 20px; margin-bottom: 28px;
    }
    .brand h1 { font-size: 2rem; color: var(--gold); letter-spacing: 0.5px; }
    .brand p { color: var(--muted); font-size: 0.95rem; }
    .status-pill {
      display: inline-flex; align-items: center; gap: 10px;
      padding: 10px 16px; border-radius: 999px; background: var(--card); border: 1px solid var(--border);
      font-weight: 600;
    }
    .dot { width: 10px; height: 10px; border-radius: 50%; background: <?= $isOnline ? '#22c55e' : '#ef4444' ?>; }
    .stats {
      display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 14px; margin-bottom: 28px;
    }
    .stat-card, .card {
      background: var(--card); border: 1px solid var(--border); border-radius: 14px; padding: 20px;
    }
    .stat-card span { display: block; color: var(--muted); font-size: 0.85rem; }
    .stat-card strong { font-size: 1.6rem; color: var(--gold); }
    .grid { display: grid; grid-template-columns: 1.1fr 0.9fr; gap: 22px; margin-bottom: 28px; }
    @media (max-width: 820px) { .grid { grid-template-columns: 1fr; } }
    h2 { font-size: 1.25rem; margin-bottom: 14px; color: var(--gold); }
    label { display: block; font-size: 0.88rem; color: var(--muted); margin: 10px 0 4px; }
    input, select {
      width: 100%; padding: 10px 12px; border-radius: 8px;
      border: 1px solid var(--border); background: #0c1120; color: var(--text); font-size: 0.95rem;
    }
    button {
      margin-top: 16px; width: 100%; padding: 12px; border: 0; border-radius: 10px;
      background: linear-gradient(135deg, #f2c94c, #d99b26); color: #111; font-weight: 700;
      font-size: 1rem; cursor: pointer;
    }
    button:hover { filter: brightness(1.06); }
    .alert { padding: 12px 14px; border-radius: 10px; margin-bottom: 16px; font-size: 0.92rem; }
    .alert.ok { background: rgba(34, 197, 94, 0.14); border: 1px solid #22c55e; color: #bbf7d0; }
    .alert.err { background: rgba(239, 68, 68, 0.14); border: 1px solid #ef4444; color: #fecaca; }
    .orders { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; margin-bottom: 28px; }
    .order { background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 16px; border-top: 4px solid var(--gold); }
    .order.solis { border-top-color: var(--solis); }
    .order.umbra { border-top-color: var(--umbra); }
    .order.aether { border-top-color: var(--aether); }
    .order.terra { border-top-color: var(--terra); }
    .order h3 { margin-bottom: 6px; font-size: 1.05rem; }
    .order p { color: var(--muted); font-size: 0.88rem; }
    ul.list { list-style: none; display: grid; gap: 8px; }
    ul.list li {
      display: flex; justify-content: space-between; padding: 10px 12px;
      background: #0d1222; border: 1px solid var(--border); border-radius: 8px; font-size: 0.92rem;
    }
    code { background: #0c1120; padding: 2px 6px; border-radius: 6px; color: #93c5fd; }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div class="brand">
        <h1><?= htmlspecialchars($serverName) ?></h1>
        <p>Academia de Aethelgard — MMORPG 2D de Magia (IP Original)</p>
      </div>
      <div class="status-pill">
        <span class="dot"></span>
        <span>Servidor <?= $isOnline ? 'ONLINE' : 'OFFLINE' ?> (<?= $onlinePlayers ?> online)</span>
      </div>
    </header>

    <section class="stats">
      <div class="stat-card"><span>Contas Registradas</span><strong><?= $totalAccounts ?></strong></div>
      <div class="stat-card"><span>Personagens Ativos</span><strong><?= $totalPlayers ?></strong></div>
      <div class="stat-card"><span>Login HTTP (OTClient)</span><strong>/login.php</strong></div>
      <div class="stat-card"><span>IP / Portas</span><strong><?= htmlspecialchars($serverIp) ?>:<?= htmlspecialchars($loginPort) ?></strong></div>
    </section>

    <?php if ($message): ?>
      <div class="alert ok"><?= htmlspecialchars($message) ?></div>
    <?php endif; ?>
    <?php if ($error): ?>
      <div class="alert err"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <section class="grid">
      <div class="card">
        <h2>Criar Conta e Personagem</h2>
        <form method="POST">
          <input type="hidden" name="action" value="register" />
          <label for="account_name">Login da Conta</label>
          <input id="account_name" name="account_name" required placeholder="ex.: rachel_mage" />

          <label for="email">E-mail (usado no login do OTClient)</label>
          <input id="email" name="email" type="email" required placeholder="voce@lumusot.com" />

          <label for="password">Senha</label>
          <input id="password" name="password" type="password" required placeholder="mínimo 4 caracteres" />

          <label for="character_name">Nome do Personagem</label>
          <input id="character_name" name="character_name" required placeholder="ex.: Lyra Solis" />

          <label for="vocation">Arquétipo Inicial (desacoplado da Ordem)</label>
          <select id="vocation" name="vocation">
            <?php foreach ($vocationLabels as $id => $label): ?>
              <option value="<?= $id ?>"><?= htmlspecialchars($label) ?></option>
            <?php endforeach; ?>
          </select>

          <label for="sex">Aparência</label>
          <select id="sex" name="sex">
            <option value="0">Feminino</option>
            <option value="1">Masculino</option>
          </select>

          <button type="submit">Criar Conta Grátis (+30 dias VIP de teste)</button>
        </form>
      </div>

      <div class="card">
        <h2>Como Conectar (OTClient)</h2>
        <ul class="list" style="margin-bottom: 18px;">
          <li><span>Webservice Login (13.x/14.x)</span><code>http://<?= htmlspecialchars($serverIp) ?>:8080/login.php</code></li>
          <li><span>Host / Porta Login TCP</span><code><?= htmlspecialchars($serverIp) ?>:<?= htmlspecialchars($loginPort) ?></code></li>
          <li><span>Porta do Jogo</span><code><?= htmlspecialchars($gamePort) ?></code></li>
          <li><span>Conta GM de Teste</span><code>@god / god</code></li>
          <li><span>Painel Arcano In-Game</span><code>Ctrl+L</code></li>
        </ul>

        <h2>Ranking (Top Jogadores)</h2>
        <ul class="list">
          <?php if (empty($highscores)): ?>
            <li><span>Nenhum personagem cadastrado ainda.</span><span>—</span></li>
          <?php else: ?>
            <?php foreach ($highscores as $idx => $p): ?>
              <li>
                <span>#<?= $idx + 1 ?> <?= htmlspecialchars($p['name']) ?></span>
                <span>Nível <?= (int)$p['level'] ?></span>
              </li>
            <?php endforeach; ?>
          <?php endif; ?>
        </ul>
      </div>
    </section>

    <h2>As 4 Ordens de Aethelgard (Passiva ~5%, Desacopladas da Vocação)</h2>
    <section class="orders">
      <div class="order solis"><h3>Ordem de Solis</h3><p>Coragem e defesa — +5% de resistência e bônus no feitiço <em>Scutum</em>.</p></div>
      <div class="order umbra"><h3>Ordem de Umbra</h3><p>Ambição e precisão — +5% de crítico leve e velocidade.</p></div>
      <div class="order aether"><h3>Ordem de Aether</h3><p>Sabedoria arcana — +5% de regeneração e economia de mana.</p></div>
      <div class="order terra"><h3>Ordem de Terra</h3><p>Lealdade e preservação — +5% de eficiência em curas e poções.</p></div>
    </section>

    <section class="card">
      <h2>Nunca jogou antes? Como jogar LumusOT em 4 passos simples</h2>
      <ul class="list" style="margin-bottom: 18px;">
        <li><span><strong>1. Crie sua conta grátis:</strong> preencha o formulário lá em cima com seu e-mail, uma senha e o nome do seu personagem.</span><span>1 min</span></li>
        <li><span><strong>2. Baixe o aplicativo do jogo (Windows):</strong> clique no botão abaixo, descompacte o arquivo <code>.zip</code> e abra o <code>otclient.exe</code>.</span><span><a href="https://github.com/opentibiabr/otclient/releases/download/4.2/otclient-windows-solution-directx.zip" target="_blank" rel="noopener" style="color:#f2c94c;font-weight:700;text-decoration:none;">Baixar Jogo (Windows) →</a></span></li>
        <li><span><strong>3. Faça login no jogo:</strong> na tela inicial do aplicativo, coloque seu e-mail, sua senha e o endereço <code>http://<?= htmlspecialchars($serverIp) ?>:8080/login.php</code>.</span><span>Entrar</span></li>
        <li><span><strong>4. Comece sua jornada mágica:</strong> fale com o <strong>Oráculo de Seleção</strong> (escolha sua Ordem), depois pegue sua varinha com o <strong>Mestre Vaelen</strong> e seu bilhete com o <strong>Guarda-Portões Bram</strong>.</span><span>Jogar!</span></li>
      </ul>

      <h2>Controles Básicos (Para Quem Nunca Jogou)</h2>
      <ul class="list">
        <li><span><strong>Andar pelo mapa:</strong> use as setinhas do teclado (↑ ↓ ← →) ou clique com o mouse onde quer ir.</span><span>Movimento</span></li>
        <li><span><strong>Conversar com personagens (NPCs):</strong> chegue perto e digite <code>hi</code> no chat; depois responda com as palavras destacadas (ex.: <code>solis</code>, <code>varinha</code>, <code>bilhete</code>, <code>curar</code>).</span><span>Diálogo</span></li>
        <li><span><strong>Usar feitiços e ver sua Ordem:</strong> aperte <code>Ctrl + L</code> para abrir o Painel Arcano ou digite o nome do feitiço no chat (ex.: <code>sanare</code> para se curar).</span><span>Magia</span></li>
        <li><span><strong>Lutar contra criaturas e pegar tesouros:</strong> clique no nome da criatura na lista <em>Battle</em> para atacar; quando vencer, clique com o botão direito nela para pegar moedas e Grimórios.</span><span>Combate</span></li>
        <li><span><strong>Aprender novos feitiços:</strong> clique com o botão direito em um <strong>Grimório</strong> na sua bolsa ou faça aulas com os professores da Academia.</span><span>Evolução</span></li>
        <li><span><strong>Ver suas missões de caça:</strong> digite <code>!tasks</code> no chat para ver qual criatura caçar e ganhar XP e moedas extras.</span><span>Missões</span></li>
      </ul>
    </section>
  </div>
</body>
</html>
