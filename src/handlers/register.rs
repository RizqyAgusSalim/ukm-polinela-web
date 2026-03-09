use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::Json,
};
use serde::{Deserialize, Serialize};
use sqlx::MySqlPool;
use chrono::{DateTime, Utc};

// ==================== MODELS ====================

#[derive(Debug, Deserialize)]
pub struct RegistrationInput {
    pub nama_lengkap: String,
    pub nim: String,
    pub program_studi: String,
    pub semester: String,
    pub olahraga: String,
    pub whatsapp: String,
    pub alasan: String,
}

#[derive(Debug, Serialize)]
pub struct RegistrationResponse {
    pub success: bool,
    pub message: String,
    pub data: Option<Registration>,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct Registration {
    pub id: i32,
    pub nama_lengkap: String,
    pub nim: String,
    pub program_studi: String,
    pub semester: String,
    pub olahraga: String,
    pub whatsapp: String,
    pub alasan: String,
    pub status: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct AdminLoginInput {
    pub username: String,
    pub password: String,
}

#[derive(Debug, Serialize)]
pub struct AdminLoginResponse {
    pub success: bool,
    pub message: String,
    pub token: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct StatusUpdate {
    pub status: String,
}

#[derive(Debug, Serialize)]
pub struct AdminStats {
    pub total: i64,
    pub pending: i64,
    pub approved: i64,
    pub rejected: i64,
}

// Helper: Convert tuple from DB to Registration struct
fn map_registration(row: (i32, String, String, String, String, String, String, String, String, DateTime<Utc>)) -> Registration {
    Registration {
        id: row.0,
        nama_lengkap: row.1,
        nim: row.2,
        program_studi: row.3,
        semester: row.4,
        olahraga: row.5,
        whatsapp: row.6,
        alasan: row.7,
        status: row.8,
        created_at: row.9,
    }
}

// ==================== HANDLERS ====================

// POST /api/register
pub async fn handle_register(
    State(pool): State<MySqlPool>,
    Json(input): Json<RegistrationInput>,
) -> (StatusCode, Json<RegistrationResponse>) {
    
    if input.nama_lengkap.is_empty() || input.nim.is_empty() {
        return (
            StatusCode::BAD_REQUEST,
            Json(RegistrationResponse {
                success: false,
                message: "Nama dan NIM wajib diisi".to_string(),
                data: None,
            }),
        );
    }

    let result = sqlx::query(
        r#"INSERT INTO registrations (nama_lengkap, nim, program_studi, semester, olahraga, whatsapp, alasan, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending')"#,
    )
    .bind(&input.nama_lengkap)
    .bind(&input.nim.to_uppercase())
    .bind(&input.program_studi)
    .bind(&input.semester)
    .bind(&input.olahraga.to_lowercase().replace(" ", "_"))
    .bind(&input.whatsapp)
    .bind(&input.alasan)
    .execute(&pool)
    .await;

    match result {
        Ok(res) => {
            let last_id = res.last_insert_id() as i32;
            
            // Ambil data dengan tuple, lalu map ke struct
            let registration = sqlx::query_as::<_, (i32, String, String, String, String, String, String, String, String, DateTime<Utc>)>(
                r#"SELECT id, nama_lengkap, nim, program_studi, semester, olahraga, whatsapp, alasan, status, created_at FROM registrations WHERE id = ?"#,
            )
            .bind(last_id)
            .fetch_one(&pool)
            .await
            .ok()
            .map(map_registration);

            (
                StatusCode::CREATED,
                Json(RegistrationResponse {
                    success: true,
                    message: "Pendaftaran berhasil!".to_string(),
                    data: registration,
                }),
            )
        }
        Err(sqlx::Error::Database(db_err)) if db_err.is_unique_violation() => (
            StatusCode::CONFLICT,
            Json(RegistrationResponse {
                success: false,
                message: "NIM sudah terdaftar".to_string(),
                data: None,
            }),
        ),
        Err(e) => {
            eprintln!("❌ Error: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(RegistrationResponse {
                    success: false,
                    message: "Terjadi kesalahan".to_string(),
                    data: None,
                }),
            )
        }
    }
}

// GET /api/registrations
pub async fn get_registrations(
    State(pool): State<MySqlPool>,
) -> Json<Vec<Registration>> {
    let rows = sqlx::query_as::<_, (i32, String, String, String, String, String, String, String, String, DateTime<Utc>)>(
        r#"SELECT id, nama_lengkap, nim, program_studi, semester, olahraga, whatsapp, alasan, status, created_at FROM registrations ORDER BY created_at DESC"#,
    )
    .fetch_all(&pool)
    .await
    .unwrap_or_default();

    let registrations: Vec<Registration> = rows.into_iter().map(map_registration).collect();
    Json(registrations)
}

// PUT /api/registrations/:id/status
pub async fn update_registration_status(
    State(pool): State<MySqlPool>,
    Path(id): Path<i32>,
    Json(update): Json<StatusUpdate>,
) -> StatusCode {
    let valid = ["pending", "approved", "rejected"];
    if !valid.contains(&update.status.as_str()) {
        return StatusCode::BAD_REQUEST;
    }

    match sqlx::query("UPDATE registrations SET status = ? WHERE id = ?")
        .bind(&update.status)
        .bind(id)
        .execute(&pool)
        .await
    {
        Ok(_) => StatusCode::OK,
        Err(_) => StatusCode::INTERNAL_SERVER_ERROR,
    }
}

// POST /api/admin/login
pub async fn admin_login(
    State(_pool): State<MySqlPool>,
    Json(input): Json<AdminLoginInput>,
) -> Json<AdminLoginResponse> {
    if input.username == "admin" && input.password == "admin123" {
        Json(AdminLoginResponse {
            success: true,
            message: "Login berhasil".to_string(),
            token: Some(format!("token_{}_{}", input.username, chrono::Utc::now().timestamp())),
        })
    } else {
        Json(AdminLoginResponse {
            success: false,
            message: "Username atau password salah".to_string(),
            token: None,
        })
    }
}

// GET /api/admin/stats
pub async fn get_admin_stats(
    State(pool): State<MySqlPool>,
) -> Json<AdminStats> {
    let total: (i64,) = sqlx::query_as("SELECT COUNT(*) FROM registrations")
        .fetch_one(&pool).await.unwrap_or((0,));
    let pending: (i64,) = sqlx::query_as("SELECT COUNT(*) FROM registrations WHERE status = 'pending'")
        .fetch_one(&pool).await.unwrap_or((0,));
    let approved: (i64,) = sqlx::query_as("SELECT COUNT(*) FROM registrations WHERE status = 'approved'")
        .fetch_one(&pool).await.unwrap_or((0,));
    let rejected: (i64,) = sqlx::query_as("SELECT COUNT(*) FROM registrations WHERE status = 'rejected'")
        .fetch_one(&pool).await.unwrap_or((0,));

    Json(AdminStats {
        total: total.0,
        pending: pending.0,
        approved: approved.0,
        rejected: rejected.0,
    })
}

// GET /api/registrations/status/:nim - Check registration status by NIM
pub async fn check_registration_status(
    State(pool): State<MySqlPool>,
    Path(nim): Path<String>,
) -> Json<serde_json::Value> {
    let registration = sqlx::query!(
        r#"
        SELECT 
            id, nama_lengkap, nim, program_studi, semester, 
            olahraga, whatsapp, alasan, status, created_at
        FROM registrations 
        WHERE nim = ?
        "#,
        nim.trim().to_uppercase()
    )
    .fetch_optional(&pool)
    .await
    .ok()
    .flatten();

    match registration {
        Some(reg) => {
            Json(serde_json::json!({
                "found": true,
                "data": {
                    "id": reg.id,
                    "nama_lengkap": reg.nama_lengkap,
                    "nim": reg.nim,
                    "program_studi": reg.program_studi,
                    "semester": reg.semester,
                    "olahraga": reg.olahraga,
                    "status": reg.status,
                    "created_at": reg.created_at
                }
            }))
        }
        None => {
            Json(serde_json::json!({
                "found": false,
                "message": "Pendaftaran tidak ditemukan"
            }))
        }
    }
}