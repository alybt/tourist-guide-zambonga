<?php

namespace App\Repository;

use App\DTO\UserDTO;
use PDO;

class UserRepository {
    private PDO $db;

    public function __construct(PDO $db) {
        $this->db = $db;
    }

    
    public function findByUsername(string $username): ?array {
        $sql = "
            SELECT 
                ul.user_ID,
                ul.user_username,
                ul.user_password,
                ul.password_salt,
                ul.failed_login_attempts,
                ul.account_locked_until,
                ul.person_ID,
                p.name_ID,
                p.contactinfo_ID,
                p.person_isPWD,
                p.person_Nationality,
                p.person_Gender,
                p.person_DateOfBirth,
                ni.name_first,
                ni.name_middle,
                ni.name_last,
                ni.name_suffix,
                ci.contactinfo_email,
                ai.account_ID,
                ai.role_ID,
                ai.account_status,
                ai.account_rating_score,
                ai.account_rating_count,
                ai.account_profilepic,
                ai.account_bio,
                ai.account_nickname,
                ai.verification_status,
                ai.email_verified_at,
                ai.phone_verified_at,
                ai.last_login_at,
                ai.login_count,
                r.role_name
            FROM User_Login ul
            INNER JOIN Person p ON ul.person_ID = p.person_ID
            LEFT JOIN Name_Info ni ON p.name_ID = ni.name_ID
            LEFT JOIN Contact_Info ci ON p.contactinfo_ID = ci.contactinfo_ID
            INNER JOIN Account_Info ai ON ul.user_ID = ai.user_ID
            INNER JOIN Role r ON ai.role_ID = r.role_ID
            WHERE ul.user_username = :username
            LIMIT 1
        ";

        $stmt = $this->db->prepare($sql);
        $stmt->execute(['username' => $username]);
        
        $result = $stmt->fetch();
        return $result ?: null;
    }
    
    public function findByEmail(string $email): ?array {
        $sql = "
            SELECT 
                ul.user_ID,
                ul.user_username,
                ci.contactinfo_email,
                ai.account_ID,
                ai.account_status
            FROM Contact_Info ci
            INNER JOIN Person p ON ci.contactinfo_ID = p.contactinfo_ID
            INNER JOIN User_Login ul ON p.person_ID = ul.person_ID
            INNER JOIN Account_Info ai ON ul.user_ID = ai.user_ID
            WHERE ci.contactinfo_email = :email
            LIMIT 1
        ";

        $stmt = $this->db->prepare($sql);
        $stmt->execute(['email' => $email]);
        
        $result = $stmt->fetch();
        return $result ?: null;
    }

    public function updateLoginTracking(int $userId, int $accountId): bool {
        $sql = "
            UPDATE Account_Info 
            SET last_login_at = NOW(),
                login_count = login_count + 1
            WHERE account_ID = :accountId
        ";

        $stmt = $this->db->prepare($sql);
        return $stmt->execute(['accountId' => $accountId]);
    }

    public function updateFailedLoginAttempts(int $userId, int $attempts): bool {
        $lockUntil = null;
        
        if ($attempts >= 5) {
            $lockUntil = date('Y-m-d H:i:s', strtotime('+30 minutes'));
        }

        $sql = "
            UPDATE User_Login 
            SET failed_login_attempts = :attempts,
                account_locked_until = :lockUntil
            WHERE user_ID = :userId
        ";

        $stmt = $this->db->prepare($sql);
        return $stmt->execute([
            'attempts' => $attempts,
            'lockUntil' => $lockUntil,
            'userId' => $userId
        ]);
    }

    public function resetFailedLoginAttempts(int $userId): bool {
        $sql = "
            UPDATE User_Login 
            SET failed_login_attempts = 0,
                account_locked_until = NULL
            WHERE user_ID = :userId
        ";

        $stmt = $this->db->prepare($sql);
        return $stmt->execute(['userId' => $userId]);
    }

    public function isAccountLocked(array $user): bool {
        if (empty($user['account_locked_until'])) {
            return false;
        }

        $lockUntil = strtotime($user['account_locked_until']);
        $now = time();

        return $lockUntil > $now;
    }

    public function getLockTimeRemaining(array $user): int {
        if (empty($user['account_locked_until'])) {
            return 0;
        }

        $lockUntil = strtotime($user['account_locked_until']);
        $now = time();
        
        if ($lockUntil <= $now) {
            return 0;
        }

        return ceil(($lockUntil - $now) / 60);
    }

    public function logActivity(int $accountId, int $actionId, string $description, ?string $ipAddress = null, ?string $userAgent = null): bool {
        $sql = "
            INSERT INTO Activity_Log (
                account_ID, 
                action_ID, 
                activity_description,
                ip_address,
                user_agent,
                activity_timestamp
            ) VALUES (
                :accountId,
                :actionId,
                :description,
                :ipAddress,
                :userAgent,
                NOW()
            )
        ";

        $stmt = $this->db->prepare($sql);
        return $stmt->execute([
            'accountId' => $accountId,
            'actionId' => $actionId,
            'description' => $description,
            'ipAddress' => $ipAddress,
            'userAgent' => $userAgent
        ]);
    }

    public function getActionIdByName(string $actionName): ?int {
        $sql = "SELECT action_ID FROM Action WHERE action_name = :actionName LIMIT 1";
        $stmt = $this->db->prepare($sql);
        $stmt->execute(['actionName' => $actionName]);
        
        $result = $stmt->fetch();
        return $result ? (int)$result['action_ID'] : null;
    }
}