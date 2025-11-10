# Paymenter Sistemi - Başlangıç Kılavuzu

## Sistemi Çalıştırma / Running the System

Paymenter sistemini başlatmak için aşağıdaki basit adımları izleyin:

### Hızlı Başlangıç / Quick Start

```bash
# Sistemi başlat / Start the system
./start.sh
```

Sistem başlatıldıktan sonra tarayıcınızda şu adresi açın:
**http://localhost:8000**

### Manuel Kurulum / Manual Installation

Eğer ilk kez kurulum yapıyorsanız:

```bash
# 1. .env dosyasını oluştur / Create .env file
cp .env.example .env

# 2. Composer bağımlılıklarını yükle / Install Composer dependencies
composer install --no-dev --optimize-autoloader

# 3. NPM bağımlılıklarını yükle / Install NPM dependencies
npm install

# 4. Uygulama anahtarını oluştur / Generate application key
php artisan key:generate

# 5. Veritabanını oluştur / Create database
touch database/database.sqlite

# 6. Veritabanı migration'ları çalıştır / Run database migrations
php artisan migrate --force --seed

# 7. Frontend'i derle / Build frontend
npm run build

# 8. Sistemi başlat / Start the system
./start.sh
```

## Geliştirme Modu / Development Mode

Geliştirme yaparken, hot-reload özelliği ile çalışmak için:

```bash
# Terminal 1: Laravel sunucusu / Laravel server
php artisan serve --port=8000

# Terminal 2: Vite development server
npm run dev

# Terminal 3: Queue worker (opsiyonel) / Queue worker (optional)
php artisan queue:work
```

## Önemli Artisan Komutları / Important Artisan Commands

```bash
# Önbelleği temizle / Clear cache
php artisan cache:clear
php artisan config:clear
php artisan view:clear

# Veritabanını sıfırla / Reset database
php artisan migrate:fresh --seed

# Storage linkini oluştur / Create storage link
php artisan storage:link

# Filament'ı optimize et / Optimize Filament
php artisan filament:optimize

# Kullanıcı oluştur / Create user (admin panel için)
php artisan make:filament-user
```

## Sistem Gereksinimleri / System Requirements

- PHP 8.2 veya üzeri / PHP 8.2 or higher
- Composer
- Node.js ve NPM
- SQLite/MySQL/MariaDB
- Redis (opsiyonel, performans için) / Redis (optional, for performance)

## Port Değiştirme / Changing Port

Varsayılan port (8000) yerine farklı bir port kullanmak için:

```bash
PORT=8080 ./start.sh
```

## Sorun Giderme / Troubleshooting

### "Port kullanımda" hatası / "Port in use" error

```bash
# Kullanımdaki portu bul / Find process using port
lsof -i :8000

# Veya farklı bir port kullan / Or use a different port
PORT=8080 ./start.sh
```

### Veritabanı hataları / Database errors

```bash
# Veritabanını yeniden oluştur / Recreate database
rm database/database.sqlite
touch database/database.sqlite
php artisan migrate --force --seed
```

### Önbellek sorunları / Cache issues

```bash
# Tüm önbelleği temizle / Clear all cache
php artisan cache:clear
php artisan config:clear
php artisan view:clear
php artisan route:clear
```

### İzin sorunları / Permission issues

```bash
# Storage ve cache klasörlerine yazma izni ver
chmod -R 775 storage bootstrap/cache
```

## Destek / Support

- Dokümantasyon: https://paymenter.org/docs/
- Discord: https://discord.gg/xB4UUT3XQg
- Demo: https://demo.paymenter.org

## Lisans / License

MIT Lisansı - Detaylar için LICENSE dosyasına bakın
MIT License - See LICENSE file for details
