#!/bin/bash

# Paymenter Sistem Başlatma Scripti
# Paymenter System Startup Script

echo "======================================"
echo "Paymenter Sistemi Başlatılıyor..."
echo "Starting Paymenter System..."
echo "======================================"
echo ""

# Renk tanımlamaları / Color definitions
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Çalışma dizinini kontrol et / Check working directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"

# Gerekli dosyaların kontrolü / Check required files
if [ ! -f ".env" ]; then
    echo -e "${RED}HATA: .env dosyası bulunamadı!${NC}"
    echo -e "${YELLOW}Lütfen önce .env.example dosyasını .env olarak kopyalayın ve düzenleyin.${NC}"
    echo ""
    echo -e "${RED}ERROR: .env file not found!${NC}"
    echo -e "${YELLOW}Please copy .env.example to .env and configure it first.${NC}"
    exit 1
fi

if [ ! -d "vendor" ]; then
    echo -e "${RED}HATA: Composer bağımlılıkları yüklenmemiş!${NC}"
    echo -e "${YELLOW}Lütfen önce 'composer install' komutunu çalıştırın.${NC}"
    echo ""
    echo -e "${RED}ERROR: Composer dependencies not installed!${NC}"
    echo -e "${YELLOW}Please run 'composer install' first.${NC}"
    exit 1
fi

# Önbelleği temizle / Clear cache
echo -e "${GREEN}► Önbellek temizleniyor... / Clearing cache...${NC}"
php artisan config:clear
php artisan cache:clear
php artisan view:clear
echo ""

# Storage linkini oluştur / Create storage link
if [ ! -L "public/storage" ]; then
    echo -e "${GREEN}► Storage linki oluşturuluyor... / Creating storage link...${NC}"
    php artisan storage:link
    echo ""
fi

# Filament optimize et / Optimize Filament
echo -e "${GREEN}► Filament optimize ediliyor... / Optimizing Filament...${NC}"
php artisan filament:optimize
echo ""

# Port kontrolü / Port check
PORT=${PORT:-8000}
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${YELLOW}UYARI: Port $PORT kullanımda! / WARNING: Port $PORT is in use!${NC}"
    echo -e "${YELLOW}Başka bir port kullanmak için PORT ortam değişkenini ayarlayın.${NC}"
    echo -e "${YELLOW}To use a different port, set the PORT environment variable.${NC}"
    echo ""
fi

# Arka plan işlemleri için queue worker'ı başlat / Start queue worker for background jobs
echo -e "${GREEN}► Arka plan işlemleri başlatılıyor... / Starting background jobs...${NC}"
php artisan queue:work --tries=3 --daemon &
QUEUE_PID=$!
echo -e "${YELLOW}Queue Worker PID: $QUEUE_PID${NC}"
echo ""

# Cleanup fonksiyonu / Cleanup function
cleanup() {
    echo ""
    echo -e "${YELLOW}► Sistem durduruluyor... / Stopping system...${NC}"
    if [ ! -z "$QUEUE_PID" ]; then
        kill $QUEUE_PID 2>/dev/null
    fi
    exit 0
}

# SIGINT ve SIGTERM sinyallerini yakala / Catch SIGINT and SIGTERM signals
trap cleanup SIGINT SIGTERM

# Web sunucusunu başlat / Start web server
echo ""
echo "======================================"
echo -e "${GREEN}✓ Sistem başarıyla başlatıldı!${NC}"
echo -e "${GREEN}✓ System started successfully!${NC}"
echo "======================================"
echo ""
echo -e "${GREEN}► Web arayüzüne erişim: / Web interface access:${NC}"
echo -e "   ${YELLOW}http://localhost:$PORT${NC}"
echo ""
echo -e "${YELLOW}Sistemi durdurmak için CTRL+C tuşlarına basın.${NC}"
echo -e "${YELLOW}Press CTRL+C to stop the system.${NC}"
echo ""

# Laravel development server'ı başlat / Start Laravel development server
php artisan serve --host=0.0.0.0 --port=$PORT

# Cleanup çağır / Call cleanup
cleanup
