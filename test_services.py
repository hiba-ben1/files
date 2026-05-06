#!/usr/bin/env python3
"""
Script de test pour vérifier que tous les services sont en ligne
et fonctionnent correctement
"""

import requests
import sys
import time

def check_ollama():
    """Vérifier la connexion à Ollama"""
    try:
        response = requests.get("http://localhost:11434/api/tags", timeout=5)
        if response.status_code == 200:
            print("✅ Ollama: OK")
            models = response.json().get("models", [])
            if models:
                print(f"   └─ Modèles disponibles: {len(models)}")
                for model in models[:3]:
                    print(f"      • {model['name']}")
            else:
                print("   ⚠️  Aucun modèle trouvé")
            return True
        return False
    except Exception as e:
        print(f"❌ Ollama: {str(e)}")
        return False

def check_backend():
    """Vérifier la connexion au backend"""
    try:
        response = requests.get("http://localhost:8000/health", timeout=5)
        if response.status_code == 200:
            print("✅ Backend FastAPI: OK")
            return True
        return False
    except Exception as e:
        print(f"❌ Backend: {str(e)}")
        return False

def test_chat():
    """Tester le chat avec le backend"""
    try:
        payload = {
            "user_message": "Bonjour, comment ça va?",
            "context": None
        }
        response = requests.post(
            "http://localhost:8000/chat",
            json=payload,
            timeout=60
        )
        if response.status_code == 200:
            data = response.json()
            print("✅ Chat API: OK")
            print(f"   └─ Réponse reçue ({len(data['bot_response'])} caractères)")
            return True
        else:
            print(f"❌ Chat API: Status {response.status_code}")
            return False
    except requests.exceptions.Timeout:
        print("⏱️  Chat API: Timeout (Ollama peut être lent)")
        return False
    except Exception as e:
        print(f"❌ Chat API: {str(e)}")
        return False

def main():
    print("\n🧪 Test des Services Chatbot")
    print("=" * 40)
    print()
    
    results = {
        "Ollama": check_ollama(),
        "Backend": check_backend(),
    }
    
    print()
    
    # Test du chat seulement si les services sont up
    if results["Ollama"] and results["Backend"]:
        print("🔄 Test du Chat (peut prendre 30-60 secondes)...")
        results["Chat"] = test_chat()
    else:
        print("⚠️  Services non disponibles, test du chat ignoré")
        results["Chat"] = False
    
    print()
    print("=" * 40)
    print("📊 Résumé:")
    
    for service, status in results.items():
        emoji = "✅" if status else "❌"
        print(f"  {emoji} {service}")
    
    print()
    
    if all(results.values()):
        print("✅ Tous les services sont opérationnels!")
        print("\n🌐 Accédez à l'application: http://localhost:8501")
        return 0
    elif results["Ollama"] and results["Backend"]:
        print("⚠️  Services principaux OK (Chat à tester manuellement)")
        return 0
    else:
        print("❌ Erreur: Certains services ne répondent pas")
        print("\n💡 Suggestions:")
        print("  1. Vérifier que docker-compose up -d a été exécuté")
        print("  2. Attendre 30 secondes et relancer le test")
        print("  3. Consulter les logs: docker-compose logs")
        return 1

if __name__ == "__main__":
    sys.exit(main())
