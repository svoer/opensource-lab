const TERRAIN = { w: 900, h: 500 };
const RAYON = 10;
const TROU = { x: 780, y: 400, r: 20 };
const BLOC = { x: 430, y: 150, w: 40, h: 350 };
const FROTTEMENT = 0.45;
const REBOND = 0.85;

function avancer(balle, dt) {
  if (balle.dedans) return balle;
  balle.x += balle.vx * dt;
  balle.y += balle.vy * dt;

  if (balle.x < RAYON) {
    balle.x = RAYON;
    balle.vx = Math.abs(balle.vx) * REBOND;
  }
  if (balle.x > TERRAIN.w - RAYON) {
    balle.x = TERRAIN.w - RAYON;
    balle.vx = -Math.abs(balle.vx) * REBOND;
  }
  if (balle.y < RAYON) {
    balle.y = RAYON;
    balle.vy = -Math.abs(balle.vy) * REBOND;
  }
  if (balle.y > TERRAIN.h - RAYON) {
    balle.y = TERRAIN.h - RAYON;
    balle.vy = -Math.abs(balle.vy) * REBOND;
  }

  const dansBlocX = balle.x > BLOC.x - RAYON && balle.x < BLOC.x + BLOC.w + RAYON;
  const dansBlocY = balle.y > BLOC.y - RAYON && balle.y < BLOC.y + BLOC.h + RAYON;
  if (dansBlocX && dansBlocY) {
    const avant = balle.x - balle.vx * dt;
    if (avant <= BLOC.x - RAYON || avant >= BLOC.x + BLOC.w + RAYON) {
      balle.x = avant;
      balle.vx = -balle.vx * REBOND;
    } else {
      balle.y -= balle.vy * dt;
      balle.vy = -balle.vy * REBOND;
    }
  }

  const ralenti = Math.max(0, 1 - FROTTEMENT * dt);
  balle.vx *= ralenti;
  balle.vy *= ralenti;

  const vitesse = Math.hypot(balle.vx, balle.vy);
  const distance = Math.hypot(balle.x - TROU.x, balle.y - TROU.y);
  if (distance < TROU.r && vitesse < 520) {
    balle.dedans = true;
    balle.vx = 0;
    balle.vy = 0;
  }
  return balle;
}
