from database import SessionLocal
import models

db = SessionLocal()

print("--- ATELIERS ---")
ateliers = db.query(models.Atelier).all()
for a in ateliers:
    print(f"- [{a.id}] {a.nom} : {a.description}")

print("\n--- LIGNES ---")
lignes = db.query(models.Ligne).all()
for l in lignes:
    print(f"- [{l.id}] {l.nom} (Atelier ID: {l.atelier_id})")

print("\n--- POSTES ---")
postes = db.query(models.Poste).all()
for p in postes:
    print(f"- [{p.id}] {p.nom} (Ligne ID: {p.ligne_id})")

print("\n--- CHECKLISTS ---")
checklists = db.query(models.Checklist).all()
for c in checklists:
    print(f"- [{c.id}] {c.titre} (Poste ID: {c.poste_id})")

db.close()