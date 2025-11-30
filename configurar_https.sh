#!/bin/bash

echo "======================================"
echo "Configurando HTTPS para Flask App"
echo "======================================"

# Crear archivo de configuración SSL
cat > /tmp/flask_app_ssl.conf << 'EOF'
<VirtualHost *:443>
    ServerName localhost

    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/servidor.crt
    SSLCertificateKeyFile /etc/apache2/ssl/servidor.key
    
    WSGIDaemonProcess flask_app_ssl python-home=/var/www/html/flask_app/venv python-path=/var/www/html/flask_app
    WSGIProcessGroup flask_app_ssl
    WSGIScriptAlias / /var/www/html/flask_app/wsgi.py

    <Directory /var/www/html/flask_app>
        WSGIProcessGroup flask_app_ssl
        WSGIApplicationGroup %{GLOBAL}
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/flask_app_ssl_error.log
    CustomLog ${APACHE_LOG_DIR}/flask_app_ssl_access.log combined
    
    SSLProtocol all -SSLv2 -SSLv3
    SSLCipherSuite HIGH:!aNULL:!MD5
</VirtualHost>
EOF

# Copiar configuración a Apache
sudo cp /tmp/flask_app_ssl.conf /etc/apache2/sites-available/

# Habilitar módulo SSL
echo "Habilitando módulo SSL..."
sudo a2enmod ssl

# Habilitar sitio HTTPS
echo "Habilitando sitio HTTPS..."
sudo a2ensite flask_app_ssl.conf

# Reiniciar Apache
echo "Reiniciando Apache..."
sudo systemctl restart apache2

echo ""
echo "======================================"
echo "✅ HTTPS Configurado!"
echo "======================================"
echo ""
echo "Accede a tu aplicación en:"
echo "https://$(hostname -I | awk '{print $1}')"
echo ""
echo "Verifica con:"
echo "sudo ss -tulpn | grep apache"
echo ""
