from database import SessionLocal, engine, Base
import models

print("Création / Mise à jour de toutes les tables en base de données...")
Base.metadata.create_all(bind=engine)
print("Succès : Toutes les tables ont été créées avec succès !")

def init_factory():
    db = SessionLocal()
    
    # 1. Atelier Peinture
    atelier_peinture = db.query(models.Atelier).filter(models.Atelier.nom == "Atelier Peinture").first()
    if not atelier_peinture:
        atelier_peinture = models.Atelier(nom="Atelier Peinture", description="Atelier de mise en peinture des pièces")
        db.add(atelier_peinture)
        db.commit()
        db.refresh(atelier_peinture)
    
    # 2. Ligne et Poste
    ligne_peinture = db.query(models.Ligne).filter(models.Ligne.nom == "Ligne Principale Peinture").first()
    if not ligne_peinture:
        ligne_peinture = models.Ligne(nom="Ligne Principale Peinture", atelier_id=atelier_peinture.id)
        db.add(ligne_peinture)
        db.commit()
        db.refresh(ligne_peinture)
        
    poste_peinture = db.query(models.Poste).filter(models.Poste.nom == "Poste Pistolet 1").first()
    if not poste_peinture:
        poste_peinture = models.Poste(nom="Poste Pistolet 1", ligne_id=ligne_peinture.id)
        db.add(poste_peinture)
        db.commit()
        db.refresh(poste_peinture)

    # 3. Checklist de test
    checklist_test = db.query(models.Checklist).filter(models.Checklist.titre == "Contrôle Pression Pistolet").first()
    if not checklist_test:
        checklist_test = models.Checklist(
            titre="Contrôle Pression Pistolet",
            description="Vérifier la pression avant le lancement de la ligne",
            poste_id=poste_peinture.id
        )
        db.add(checklist_test)
        db.commit()

    db.close()
    print("Structure initiale de l'usine et checklist injectées avec succès !")

if __name__ == "__main__":
    init_factory()