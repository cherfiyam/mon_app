from getpass import getpass

from pwdlib import PasswordHash
from sqlalchemy.exc import IntegrityError

from database import SessionLocal
from models import User

hasher = PasswordHash.recommended()


def create_admin():
    with SessionLocal() as db:
        # Ne pas créer un deuxième administrateur par erreur
        admin = db.query(User).filter(
            User.role == "administrateur"
        ).first()

        if admin:
            print("Un compte administrateur existe déjà.")
            print("Aucun compte n'a été créé.")
            return

        badge = input("Identifiant administrateur : ").strip().upper()
        nom = input("Nom : ").strip()
        prenom = input("Prénom : ").strip()
        email = input("Email (facultatif) : ").strip() or None

        if not badge or not nom or not prenom:
            print("Erreur : identifiant, nom et prénom obligatoires.")
            return

        if db.query(User).filter(User.badge == badge).first():
            print("Erreur : cet identifiant existe déjà.")
            return

        password = getpass("Mot de passe (12 caractères minimum) : ")
        confirmation = getpass("Confirmer le mot de passe : ")

        if len(password) < 12:
            print("Erreur : le mot de passe doit contenir 12 caractères minimum.")
            return

        if password != confirmation:
            print("Erreur : les mots de passe ne correspondent pas.")
            return

        user = User(
            badge=badge,
            nom=nom,
            prenom=prenom,
            email=email,
            password_hash=hasher.hash(password),
            role="administrateur",
            actif=True,
        )

        db.add(user)

        try:
            db.commit()
            print("\nCompte administrateur créé avec succès.")
            print(f"Identifiant : {badge}")
            print("Tu peux maintenant te connecter.")
        except IntegrityError:
            db.rollback()
            print("Erreur : identifiant ou email déjà utilisé.")


if __name__ == "__main__":
    create_admin()