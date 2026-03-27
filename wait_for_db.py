#!/usr/bin/env python
"""Script para esperar a que MySQL esté disponible."""

import socket
import time
import sys

def is_port_open(host, port, timeout=2):
    """Verifica si un puerto está abierto."""
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.settimeout(timeout)
    try:
        result = sock.connect_ex((host, port))
        return result == 0
    finally:
        sock.close()

if __name__ == "__main__":
    host = sys.argv[1] if len(sys.argv) > 1 else "db"
    port = int(sys.argv[2]) if len(sys.argv) > 2 else 3306
    max_retries = int(sys.argv[3]) if len(sys.argv) > 3 else 30
    
    print(f"Esperando a {host}:{port}...")
    
    for i in range(max_retries):
        if is_port_open(host, port):
            print(f"✓ {host}:{port} está disponible!")
            time.sleep(2)  # Dar tiempo adicional para que MySQL esté completamente listo
            sys.exit(0)
        
        print(f"  Intento {i+1}/{max_retries}: {host}:{port} no está disponible aún...")
        time.sleep(2)
    
    print(f"✗ Error: {host}:{port} no respondió después de {max_retries * 2} segundos")
    sys.exit(1)
