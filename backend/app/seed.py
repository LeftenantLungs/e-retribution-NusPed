from sqlalchemy.orm import Session

from .models import (
    Destination,
    HistoricalUpload,
    HistoricalVisitRow,
    RetributionRate,
    Ticket,
    User,
    hash_password,
)


def seed_database(db: Session) -> None:
    if db.query(User).count() == 0:
        db.add_all([
            User(
                name="I Putu Erlang Erdiana",
                email="admin@klungkungkab.go.id",
                password_hash=hash_password("admin123"),
                role="admin",
                location_or_origin="Dinas Pariwisata Klungkung",
            ),
            User(
                name="Officer Wayan Sudiarta",
                email="wayan@klungkungkab.go.id",
                password_hash=hash_password("officer123"),
                role="officer",
                location_or_origin="Toya Pakeh Harbor",
            ),
            User(
                name="Officer Kadek Mahendra",
                email="kadek.officer@klungkungkab.go.id",
                password_hash=hash_password("officer123"),
                role="officer",
                location_or_origin="Banjar Nyuh Harbor",
            ),
            User(
                name="Alex Morgan",
                email="alex.morgan@email.com",
                password_hash=hash_password("tourist123"),
                role="tourist",
                location_or_origin="Australia",
            ),
            User(
                name="Sofia Tan",
                email="sofia.tan@email.com",
                password_hash=hash_password("tourist123"),
                role="tourist",
                location_or_origin="Indonesia",
            ),
        ])

    if db.query(RetributionRate).count() == 0:
        db.add(
            RetributionRate(
                domestic_adult=15000,
                domestic_child=10000,
                foreign_adult=25000,
                foreign_child=15000,
                service_fee=2000,
                policy_note="OGOD Policy · Jul 2026",
            )
        )

    if db.query(Destination).count() == 0:
        db.add_all([
            Destination(
                slug="kelingking",
                name="Kelingking Beach",
                region="WEST COAST",
                location_detail="West Coast · Bunga Mekar, Nusa Penida",
                category="Cliffs",
                best_time="Best before 9 AM",
                safety_tip="Wear grippy shoes. Enjoy from the cliff viewpoint.",
                description="Iconic limestone coastal ridge overlooking clear turquoise waters.",
                image_asset="assets/images/kelingking_beach.jpg",
                featured=True,
            ),
            Destination(
                slug="diamond",
                name="Diamond Beach",
                region="EAST COAST",
                location_detail="East Coast · Pejukutan, Nusa Penida",
                category="Beaches",
                best_time="Best 7-9 AM",
                safety_tip="Steep limestone stairs; bring water & check sea.",
                description="Dramatic diamond-shaped sea stack and white sandy cove.",
                image_asset="assets/images/diamond_beach.jpg",
                featured=True,
            ),
            Destination(
                slug="billabong",
                name="Angel's Billabong",
                region="WEST COAST",
                location_detail="West Coast · Sakti, Nusa Penida",
                category="Nature",
                best_time="Low tide only",
                safety_tip="Stay out of rough swell. Follow local safety signs.",
                description="Natural emerald-turquoise infinity tide pool framed by limestone cliffs.",
                image_asset="assets/images/angels_billabong.jpg",
                featured=True,
            ),
            Destination(
                slug="broken",
                name="Broken Beach (Pasih Uug)",
                region="WEST COAST",
                location_detail="West Coast · Bunga Mekar, Nusa Penida",
                category="Nature",
                best_time="Morning · Clear sky",
                safety_tip="Walk along the marked rim trail; keep away from edges.",
                description="Circular coastal cavern with a sweeping natural stone arch.",
                image_asset="assets/images/broken_beach.jpg",
                featured=False,
            ),
            Destination(
                slug="crystal",
                name="Crystal Bay",
                region="WEST COAST",
                location_detail="West Coast · Sakti, Nusa Penida",
                category="Beaches",
                best_time="Afternoon · Sunset",
                safety_tip="Calm sandy cove ideal for snorkeling & swimming.",
                description="Sheltered palm-lined bay with clear turquoise water and sunset views.",
                image_asset="assets/images/crystal_bay.jpg",
                featured=False,
            ),
        ])

    if db.query(Ticket).count() == 0:
        db.add_all([
            Ticket(
                ticket_code="NP-261124-0842",
                visit_date="2026-11-24",
                lead_visitor="Alex Morgan",
                nationality="Australia",
                category="foreign",
                adults=2,
                children=1,
                total_paid=67000,
                payment_method="QRIS · Midtrans",
                status="valid",
            ),
            Ticket(
                ticket_code="NP-261112-0318",
                visit_date="2026-11-12",
                lead_visitor="Alex Morgan",
                nationality="Australia",
                category="foreign",
                adults=2,
                children=1,
                total_paid=67000,
                payment_method="QRIS",
                status="used",
                note="Checked in at Toya Pakeh · Officer Wayan",
            ),
            Ticket(
                ticket_code="NP-261108-0221",
                visit_date="2026-11-08",
                lead_visitor="Sofia Tan",
                nationality="Indonesia",
                category="domestic",
                adults=2,
                children=0,
                total_paid=32000,
                payment_method="Virtual Account",
                status="used",
                note="Checked in at Toya Pakeh · Officer Wayan",
            ),
            Ticket(
                ticket_code="NP-261021-0117",
                visit_date="2026-10-21",
                lead_visitor="Alex Morgan",
                nationality="Australia",
                category="foreign",
                adults=1,
                children=0,
                total_paid=27000,
                payment_method="Credit / Debit Card",
                status="refunded",
                note="Refund processed via Dinas Pariwisata",
            ),
        ])

    if db.query(HistoricalUpload).count() == 0:
        upload = HistoricalUpload(
            file_name="nusa_penida_visits_2025_sample.csv",
            row_count=6,
            date_range="2025-07 to 2025-12",
        )
        db.add(upload)
        db.flush()
        sample_rows = [
            ("2025-07", 21400, 39800, False),
            ("2025-08", 22900, 42100, False),
            ("2025-09", 18500, 31900, False),
            ("2025-10", 16200, 26100, False),
            ("2025-11", 12800, 19600, False),
            ("2025-12", 19400, 28900, False),
        ]
        for ym, dom, for_, cov in sample_rows:
            db.add(
                HistoricalVisitRow(
                    upload_id=upload.id,
                    year_month=ym,
                    domestic_visitors=dom,
                    foreign_visitors=for_,
                    total_visitors=dom + for_,
                    covid_period=cov,
                )
            )

    db.commit()
