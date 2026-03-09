use axum::{
    routing::{get, post, put},
    Router,
};
use tower_http::services::ServeDir;
use tower_http::cors::{CorsLayer, Any};
use std::net::SocketAddr;
use sqlx::MySqlPool;
use dotenvy::dotenv;

// Modules
mod config;
mod handlers;
mod models;
mod utils;

use config::database::connect_database;
use handlers::register::{
    handle_register,
    get_registrations,
    update_registration_status,
    admin_login,
    get_admin_stats,
    check_registration_status,
};

#[derive(Clone)]
struct AppState {
    db: MySqlPool,
}

#[tokio::main]
async fn main() {
    // Load .env file
    dotenv().ok();
    
    // Config
    let database_url = std::env::var("DATABASE_URL")
        .expect("DATABASE_URL must be set in .env file");
    let port = std::env::var("SERVER_PORT")
        .unwrap_or_else(|_| "3000".to_string());

    // Connect to database
    let pool = connect_database(&database_url)
        .await
        .expect("Failed to connect to database");
    
    println!("✅ Connected to database: {}", database_url);

    // App state
    let state = AppState { db: pool };

    // CORS config
    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    // API routes
    let api_routes = Router::new()
        .route("/register", post(handle_register))
        .route("/registrations", get(get_registrations))
        .route("/registrations/:id/status", put(update_registration_status))
        .route("/registrations/status/:nim", get(check_registration_status))
        .route("/admin/login", post(admin_login))
        .route("/admin/stats", get(get_admin_stats))
        .with_state(state.db.clone());

    // Main app
    let app = Router::new()
        // Cek status page
        .route("/cek-status", get(|| async { 
            axum::response::Redirect::temporary("/cek-status.html") 
        }))
        // Admin page route
        .route("/admin", get(|| async { 
            axum::response::Redirect::temporary("/admin.html") 
        }))
        // API routes
        .nest("/api", api_routes)
        // Public routes
        .route("/", get(|| async { 
            axum::response::Redirect::temporary("/index.html") 
        }))
        // Serve static files
        .fallback_service(
            ServeDir::new("public")
                .append_index_html_on_directories(true)
        )
        .layer(cors)
        .with_state(state);

    // Start server
    let addr: SocketAddr = format!("0.0.0.0:{}", port).parse().unwrap();
    println!("\n🚀 ========================================");
    println!("🚀 Server berjalan di http://{}", addr);
    println!("🚀 ========================================");
    println!("📝 Public Page:  http://{}/", addr);
    println!("🔐 Admin Panel:  http://{}/admin", addr);
    println!("📡 API Endpoint: http://{}/api/register", addr);
    println!("🗄️  Database:    {}", database_url);
    println!("🚀 ========================================\n");
    
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}