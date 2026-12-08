from database import engine, Base
import models  # Importe tous vos modèles (Atelier, Ligne, Poste, User, Anomalie, etc.)
from sqlalchemy import text

print("⏳ Nettoyage complet de la base de données (avec CASCADE)...")

with engine.connect() as connection:
    # Supprime tout le schéma public (tables, contraintes, dépendances) d'un coup
    connection.execute(text("DROP SCHEMA public CASCADE;"))
    connection.execute(text("CREATE SCHEMA public;"))
    connection.commit()

print("✨ Recréation propre de toutes les tables et liaisons...")
Base.metadata.create_all(bind=engine)

print("✅ Base de données réinitialisée et prête à l'emploi !")