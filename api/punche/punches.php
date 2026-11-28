<?php

header('Access-Control-Allow-Origin: http://localhost:4200'); // پورت فرانت
header('Access-Control-Allow-Methods: GET, POST, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Credentials: true');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

include '../core/db.php';

// ---------- احراز هویت ساده با token ----------
$token = $_GET['token'] ?? ($_POST['token'] ?? null);
if (!$token) {
    http_response_code(401);
    echo json_encode(['error' => 'token required']);
    exit;
}

// توکن را به user_id نگاشت کن (نمونه: جدول sessions یا ستون token در users)
$stmt = $pdo->prepare('SELECT id FROM users WHERE token = ? LIMIT 1');
$stmt->execute([$token]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$user) {
    http_response_code(401);
    echo json_encode(['error' => 'invalid token']);
    exit;
}
$userId = (int)$user['id'];

// ---------- خواندن بدنه JSON ----------
function body(): array
{
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

$action = $_GET['action'] ?? '';
$method = $_SERVER['REQUEST_METHOD'];

// اگر از مسیرهای جدا استفاده می‌کنی، این بلوک را با routing خودت عوض کن.
// اینجا فرض می‌کنیم: /api/punches.php?action=add|edit|delete
// و برای لیست: GET /api/punches.php?action=list

try {
    switch ($action) {

        // ---------- LIST ----------
        case 'list':
            if ($method !== 'GET') {
                http_response_code(405);
                exit;
            }
            $stmt = $pdo->prepare(
                'SELECT id, user_id, punch_date, punch_time
                 FROM punches
                 WHERE user_id = ?
                 ORDER BY punch_date, punch_time'
            );
            $stmt->execute([$userId]);
            echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
            break;

        // ---------- ADD ----------
        case 'add':
            if ($method !== 'POST') {
                http_response_code(405);
                exit;
            }
            $b = body();
            $date = $b['punch_date'] ?? '';
            $time = $b['punch_time'] ?? '';

            if (
                !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) ||
                !preg_match('/^\d{2}:\d{2}(:\d{2})?$/', $time)
            ) {
                http_response_code(422);
                echo json_encode(['error' => 'invalid date/time']);
                exit;
            }
            if (strlen($time) === 5) $time .= ':00';

            try {
                $stmt = $pdo->prepare(
                    'INSERT INTO punches (user_id, punch_date, punch_time)
                     VALUES (?, ?, ?)'
                );
                $stmt->execute([$userId, $date, $time]);
                $id = (int)$pdo->lastInsertId();

                $stmt = $pdo->prepare(
                    'SELECT id, user_id, punch_date, punch_time
                     FROM punches WHERE id = ?'
                );
                $stmt->execute([$id]);
                echo json_encode($stmt->fetch(PDO::FETCH_ASSOC));
            } catch (PDOException $e) {
                // 1062 = duplicate entry (uq_user_date_time)
                if ($e->errorInfo[1] === 1062) {
                    http_response_code(409);
                    echo json_encode(['error' => 'duplicate punch']);
                } else {
                    throw $e;
                }
            }
            break;

        // ---------- EDIT ----------
        case 'edit':
            if ($method !== 'POST') {
                http_response_code(405);
                exit;
            }
            $b = body();
            $id = isset($b['id']) ? (int)$b['id'] : 0;
            $time = $b['punch_time'] ?? '';

            if ($id <= 0 || !preg_match('/^\d{2}:\d{2}(:\d{2})?$/', $time)) {
                http_response_code(422);
                echo json_encode(['error' => 'invalid id/time']);
                exit;
            }
            if (strlen($time) === 5) $time .= ':00';

            // فقط رکورد خود کاربر قابل ویرایش باشد
            $stmt = $pdo->prepare(
                'UPDATE punches SET punch_time = ?
                 WHERE id = ? AND user_id = ?'
            );
            $stmt->execute([$time, $id, $userId]);

            if ($stmt->rowCount() === 0) {
                // یا وجود ندارد، یا مال این کاربر نیست، یا زمان تغییری نکرده
                $chk = $pdo->prepare(
                    'SELECT id FROM punches WHERE id = ? AND user_id = ?'
                );
                $chk->execute([$id, $userId]);
                if (!$chk->fetch()) {
                    http_response_code(404);
                    echo json_encode(['error' => 'not found']);
                    exit;
                }
            }

            $stmt = $pdo->prepare(
                'SELECT id, user_id, punch_date, punch_time
                 FROM punches WHERE id = ? AND user_id = ?'
            );
            $stmt->execute([$id, $userId]);
            echo json_encode($stmt->fetch(PDO::FETCH_ASSOC));
            break;

        // ---------- DELETE ----------
        case 'delete':
            // چون سرویس فرانت با GET صدا می‌زند:
            if ($method !== 'GET' && $method !== 'DELETE') {
                http_response_code(405);
                exit;
            }
            $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
            if ($id <= 0) {
                http_response_code(422);
                echo json_encode(['error' => 'invalid id']);
                exit;
            }
            $stmt = $pdo->prepare(
                'DELETE FROM punches WHERE id = ? AND user_id = ?'
            );
            $stmt->execute([$id, $userId]);
            echo json_encode(['ok' => true, 'deleted' => $stmt->rowCount()]);
            break;

        default:
            http_response_code(404);
            echo json_encode(['error' => 'unknown action']);
    }
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['error' => 'server error', 'detail' => $e->getMessage()]);
}
