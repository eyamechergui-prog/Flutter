import sqlite3
from pathlib import Path
from datetime import datetime


# Localisation de la base de données
BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "contacts.db"


def migrer():

    if not DB_PATH.exists():

        print("Base de données introuvable.")
        return

    # Création du nom du fichier de sauvegarde
    date = datetime.now().strftime("%Y%m%d_%H%M%S_%f")

    backup_path = BASE_DIR / f"contacts_backup_{date}.db"

    # Connexion à la base existante
    conn = sqlite3.connect(DB_PATH)

    try:

        conn.execute("PRAGMA foreign_keys = ON")

        # Vérifier la structure actuelle
        colonnes = conn.execute(
            "PRAGMA table_info(persons)"
        ).fetchall()

        noms_colonnes = [
            colonne[1] for colonne in colonnes
        ]

        if not colonnes:
            print("La table persons est introuvable.")
            return

        # Éviter une double migration
        if "owner_id" in noms_colonnes:

            print("La migration est déjà effectuée.")
            return

        # Sauvegarder la base avant modification
        with sqlite3.connect(backup_path) as backup:

            conn.backup(backup)

        print(f"Sauvegarde créée : {backup_path.name}")

        # Commencer une transaction
        conn.execute("BEGIN IMMEDIATE")

        # Nombre de contacts avant migration
        nombre_avant = conn.execute(
            "SELECT COUNT(*) FROM persons"
        ).fetchone()[0]

        # Créer la nouvelle structure
        conn.execute("""
            CREATE TABLE persons_new (
                id INTEGER PRIMARY KEY,
                nom VARCHAR NOT NULL,
                prenom VARCHAR NOT NULL,
                telephone VARCHAR NOT NULL,
                owner_id INTEGER,

                FOREIGN KEY (owner_id)
                    REFERENCES users(id),

                CONSTRAINT uq_owner_telephone
                    UNIQUE (owner_id, telephone)
            )
        """)

        # Copier les anciens contacts
        # sans leur attribuer arbitrairement un propriétaire
        conn.execute("""
            INSERT INTO persons_new (
                id,
                nom,
                prenom,
                telephone,
                owner_id
            )
            SELECT
                id,
                nom,
                prenom,
                telephone,
                NULL
            FROM persons
        """)

        # Vérifier que tous les contacts ont été copiés
        nombre_apres = conn.execute(
            "SELECT COUNT(*) FROM persons_new"
        ).fetchone()[0]

        if nombre_avant != nombre_apres:

            raise RuntimeError(
                "Le nombre de contacts ne correspond pas."
            )

        # Remplacer l'ancienne table
        conn.execute("DROP TABLE persons")

        conn.execute("""
            ALTER TABLE persons_new
            RENAME TO persons
        """)

        # Recréer les index SQL
        conn.execute("""
            CREATE INDEX ix_persons_id
            ON persons(id)
        """)

        conn.execute("""
            CREATE INDEX ix_persons_nom
            ON persons(nom)
        """)

        conn.execute("""
            CREATE INDEX ix_persons_telephone
            ON persons(telephone)
        """)

        conn.execute("""
            CREATE INDEX ix_persons_owner_id
            ON persons(owner_id)
        """)

        # Vérifier les clés étrangères
        erreurs = conn.execute(
            "PRAGMA foreign_key_check"
        ).fetchall()

        if erreurs:

            raise RuntimeError(
                "Erreur de clé étrangère."
            )

        # Enregistrer la migration
        conn.commit()

        print("Migration effectuée avec succès.")
        print(f"Contacts conservés : {nombre_apres}")
        print("Les comptes utilisateurs sont conservés.")

    except Exception as erreur:

        conn.rollback()

        print(f"Erreur : {erreur}")

        raise

    finally:

        conn.close()


if __name__ == "__main__":

    migrer()