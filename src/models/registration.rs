use serde::{Deserialize, Serialize};

#[derive(Debug, Deserialize, Serialize)]
pub struct RegistrationForm {
    pub nama_lengkap: String,
    pub nim: String,
    pub program_studi: String,
    pub semester: String,
    pub olahraga: String,
    pub whatsapp: String,
    pub alasan: String,
}