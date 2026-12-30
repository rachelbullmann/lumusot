<?php
declare(strict_types=1);

require_once __DIR__ . '/db.php';

header('Content-Type: application/json; charset=utf-8');

$raw = file_get_contents('php://input');
$req = json_decode($raw ?: '{}', true);
if (!is_array($req)) {
    $req = [];
}

$type = $req['type'] ?? '';
$serverName = getenv('LUMUSOT_SERVER_NAME') ?: 'LumusOT';
$serverIp   = getenv('SERVER_IP') ?: '127.0.0.1';
$gamePort   = (int)(getenv('GAME_PORT') ?: 7172);

try {
    $pdo = lumusot_db();

    if ($type === 'cacheinfo') {
        $online = (int)$pdo->query('SELECT COUNT(*) FROM players_online')->fetchColumn();
        echo json_encode([
            'playersonline' => $online,
            'twitchstreams' => 0,
            'twitchviewer' => 0,
            'gamingyoutubestreams' => 0,
            'gamingyoutubeviewer' => 0,
        ]);
        exit;
    }

    if ($type === 'boostedcreature') {
        echo json_encode([
            'boostedcreature' => true,
            'raceid' => 21,
        ]);
        exit;
    }

    if ($type === 'login') {
        $email = trim((string)($req['email'] ?? ''));
        $password = (string)($req['password'] ?? '');

        if ($email === '' || $password === '') {
            echo json_encode(['errorCode' => 3, 'errorMessage' => 'E-mail e senha são obrigatórios.']);
            exit;
        }

        $stmt = $pdo->prepare('SELECT id, name, email, password, premdays, lastday FROM accounts WHERE email = :email OR name = :name LIMIT 1');
        $stmt->execute([':email' => $email, ':name' => $email]);
        $account = $stmt->fetch();

        if (!$account || strtolower($account['password']) !== sha1($password)) {
            echo json_encode(['errorCode' => 3, 'errorMessage' => 'E-mail ou senha inválidos.']);
            exit;
        }

        $pStmt = $pdo->prepare(
            'SELECT name, level, vocation, sex, looktype, lookhead, lookbody, looklegs, lookfeet, lookaddons
             FROM players WHERE account_id = :aid AND deletion = 0 ORDER BY id ASC'
        );
        $pStmt->execute([':aid' => (int)$account['id']]);
        $rows = $pStmt->fetchAll();

        $characters = [];
        foreach ($rows as $row) {
            $characters[] = [
                'worldid' => 0,
                'name' => $row['name'],
                'ismale' => ((int)$row['sex'] === 1),
                'tutorial' => false,
                'level' => (int)$row['level'],
                'vocation' => (string)$row['vocation'],
                'outfitid' => (int)$row['looktype'],
                'headcolor' => (int)$row['lookhead'],
                'torsocolor' => (int)$row['lookbody'],
                'legscolor' => (int)$row['looklegs'],
                'detailcolor' => (int)$row['lookfeet'],
                'addonsflags' => (int)$row['lookaddons'],
                'ishidden' => false,
                'istournamentparticipant' => false,
                'remainingdailytournamentplaytime' => 0,
            ];
        }

        $premUntil = time() + ((int)$account['premdays'] * 86400);
        echo json_encode([
            'session' => [
                'sessionkey' => $account['email'] . "\n" . $password,
                'lastlogintime' => time(),
                'ispremium' => ((int)$account['premdays'] > 0),
                'premiumuntil' => $premUntil,
                'status' => 'active',
                'returnernotification' => false,
                'showrewardnews' => false,
                'isreturner' => true,
                'fpstracking' => false,
                'optiontracking' => false,
                'emailcoderequest' => false,
            ],
            'playdata' => [
                'worlds' => [[
                    'id' => 0,
                    'name' => $serverName,
                    'externaladdress' => $serverIp,
                    'externalport' => $gamePort,
                    'externaladdressprotected' => $serverIp,
                    'externalportprotected' => $gamePort,
                    'externaladdressunprotected' => $serverIp,
                    'externalportunprotected' => $gamePort,
                    'previewstate' => 0,
                    'location' => 'BRA',
                    'anticheatprotection' => false,
                    'pvptype' => 0,
                    'istournamentworld' => false,
                    'restrictedstore' => false,
                    'currenttournamentphase' => 2,
                ]],
                'characters' => $characters,
            ],
        ]);
        exit;
    }

    echo json_encode([
        'server' => $serverName,
        'status' => lumusot_server_online() ? 'online' : 'offline',
        'endpoint' => 'LumusOT Canary Login Webservice',
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['errorCode' => 500, 'errorMessage' => 'Erro interno no serviço de login.']);
}
