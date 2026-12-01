"""Single admin account on an isolated SQLite database."""
import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
os.environ["DATABASE_URL"] = "sqlite://"

from fastapi import HTTPException
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from database.database import Base
import models  # noqa: F401
from admin import init_admin
from admin.dependencies import require_super_admin
from models.user import User
from utils.dependencies import require_admin


class AdminAccountTests(unittest.TestCase):
    def test_old_admin_is_renamed_and_only_admin_role_is_allowed(self):
        engine = create_engine("sqlite://", poolclass=StaticPool)
        Base.metadata.create_all(engine)
        sessions = sessionmaker(bind=engine)
        with sessions() as db:
            db.add(User(full_name="Cũ", email="old-admin@gmail.com", password_hash="x", role="ADMIN", status=True))
            db.commit()
        with patch.object(init_admin, "SessionLocal", sessions), \
                patch.object(init_admin, "ADMIN_EMAIL", "admin@gmail.com"), \
                patch.object(init_admin, "hash_password", lambda value: "hashed"), \
                patch.object(init_admin, "verify_password", lambda *_: False):
            init_admin.ensure_single_admin()
        with sessions() as db:
            admin = db.query(User).one()
            self.assertEqual((admin.email, admin.role, admin.password_hash), ("admin@gmail.com", "ADMIN", "hashed"))
            # A machine whose ADMIN_EMAIL differs must not lock the admin out of editing.
            admin.email = "other@gmail.com"
            for check in (require_admin, require_super_admin):
                self.assertIs(check(admin), admin)
            for role in ("CUSTOMER", "STAFF"):
                admin.role = role
                for check in (require_admin, require_super_admin):
                    with self.assertRaises(HTTPException):
                        check(admin)
        engine.dispose()


if __name__ == "__main__":
    unittest.main()
