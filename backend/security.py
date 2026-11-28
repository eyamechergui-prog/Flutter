# ==================================================
# IMPORTATIONS
# ==================================================

# Importation pour accéder aux variables d'environnement
import os

# Importation pour localiser le fichier .env
from pathlib import Path

# Importation pour charger les variables du fichier .env
from dotenv import load_dotenv

# Importation pour hacher les mots de passe
import bcrypt

# Importation pour générer et vérifier les jetons JWT
import jwt

# Importation pour gérer les dates et l'expiration
from datetime import datetime, timedelta, timezone


# ==================================================
# CHARGEMENT DES VARIABLES D'ENVIRONNEMENT
# ==================================================

# Localiser le dossier backend
BASE_DIR = Path(__file__).resolve().parent

# Charger automatiquement le fichier .env
load_dotenv(BASE_DIR / ".env", override=True)


# ==================================================
# CONFIGURATION JWT
# ==================================================

# Récupérer la clé secrète depuis le fichier .env
SECRET = os.getenv("JWT_SECRET")

# Vérifier que la clé secrète est disponible
if not SECRET:
    raise RuntimeError(
        "JWT_SECRET est absente du fichier .env "
        "et des variables d'environnement"
    )

# Algorithme utilisé pour signer les jetons JWT
ALGORITHM = "HS256"

# Durée de validité du jeton : 60 minutes
ACCESS_TOKEN_EXPIRE_MINUTES = 60


# ==================================================
# HACHAGE DU MOT DE PASSE
# ==================================================

def hacher(mdp: str) -> str:

    # Convertir le mot de passe en octets
    password_bytes = mdp.encode("utf-8")

    # Générer un sel aléatoire et hacher le mot de passe
    hashed = bcrypt.hashpw(
        password_bytes,
        bcrypt.gensalt()
    )

    # Convertir le résultat en texte
    # pour l'enregistrer dans SQLite
    return hashed.decode("utf-8")


# ==================================================
# VÉRIFICATION DU MOT DE PASSE
# ==================================================

def verifier(mdp: str, password_hash: str) -> bool:

    try:

        # Comparer le mot de passe saisi
        # avec le mot de passe haché dans SQLite
        return bcrypt.checkpw(
            mdp.encode("utf-8"),
            password_hash.encode("utf-8")
        )

    except ValueError:

        # Retourner False si le mot de passe
        # ou le hachage est invalide
        return False


# ==================================================
# GÉNÉRATION DU JETON JWT
# ==================================================

def creer_jeton(user: str) -> str:

    # Calculer la date d'expiration du jeton
    expiration = datetime.now(timezone.utc) + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    # Construire le contenu du jeton JWT
    payload = {

        # Identifiant de l'utilisateur
        "sub": user,

        # Date d'expiration
        "exp": expiration
    }

    # Générer et signer le jeton JWT
    return jwt.encode(
        payload,
        SECRET,
        algorithm=ALGORITHM
    )


# ==================================================
# VÉRIFICATION DU JETON JWT
# ==================================================

def verifier_jeton(token: str) -> str:

    # Décoder le jeton et vérifier :
    # - sa signature
    # - son algorithme
    # - sa date d'expiration
    # - la présence de l'identifiant utilisateur

    payload = jwt.decode(
        token,
        SECRET,
        algorithms=[ALGORITHM],
        options={
            "require": ["sub", "exp"]
        }
    )

    # Retourner l'identifiant de l'utilisateur
    return payload["sub"]