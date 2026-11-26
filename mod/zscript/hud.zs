// CyberDoom — HUD minimalista neón (sustituye la barra clásica)
class CyberStatusBar : BaseStatusBar
{
	Font fNum, fNumGlow, fLab, fLabGlow;
	double u;           // unidad = alto pantalla / 1080
	int W, H;

	const CYAN    = 0xFF22F0FF;
	const MAGENTA = 0xFFFF2BD6;
	const PINK    = 0xFFFF3B6B;
	const DIMTXT  = 0xFF7FA8C8;

	override void Init()
	{
		Super.Init();
		SetSize(0, 320, 200);   // 0 = la vista 3D ocupa toda la pantalla
		fNum     = Font.GetFont("cybernum");
		fNumGlow = Font.GetFont("cybernumglow");
		fLab     = Font.GetFont("cyberlabel");
		fLabGlow = Font.GetFont("cyberlabelglow");
	}

	override void Draw(int state, double TicFrac)
	{
		Super.Draw(state, TicFrac);
		if (state == HUD_None || state == HUD_AltHud) return;
		W = Screen.GetWidth(); H = Screen.GetHeight(); u = H / 1080.0;
		DrawShade();
		DrawVitals();
		DrawWeapon();
		DrawKeys();
		if (!automapactive) DrawCrosshair();
	}

	// ---------- primitivas ----------
	void Txt(Font f, Font g, String s, double x, double y, double sc, Color c, bool right = false, double glow = 0.7)
	{
		double w = f.StringWidth(s) * sc * u;
		if (right) x -= w;
		if (glow > 0)
			Screen.DrawText(g, Font.CR_UNTRANSLATED, x, y, s, DTA_ScaleX, sc * u, DTA_ScaleY, sc * u,
				DTA_FillColor, c, DTA_LegacyRenderStyle, STYLE_Add, DTA_Alpha, glow);
		Screen.DrawText(f, Font.CR_UNTRANSLATED, x, y, s, DTA_ScaleX, sc * u, DTA_ScaleY, sc * u, DTA_FillColor, c);
	}

	void Box(double x, double y, double w, double h, Color c, double a = 1.0)
	{
		Screen.Dim(c, a, int(x), int(y), int(max(w, 1)), int(max(h, 1)));
	}

	// Barra segmentada estilo interfaz
	void SegBar(double x, double y, double w, double h, double frac, Color c, int segs = 24)
	{
		double gap = 4 * u, sw = (w - gap * (segs - 1)) / segs;
		int lit = int(ceil(clamp(frac, 0, 1) * segs));
		for (int i = 0; i < segs; i++)
		{
			double sx = x + i * (sw + gap);
			if (i < lit) { Box(sx, y - 3 * u, sw, h + 6 * u, c, 0.18); Box(sx, y, sw, h, c, 0.95); }
			else Box(sx, y, sw, h, c, 0.12);
		}
	}

	void Bracket(double x, double y, double len, bool flip, Color c)
	{
		double d = flip ? -1 : 1;
		Screen.DrawThickLine(x, y, x + d * len * u, y, 2 * u, c, 220);
		Screen.DrawThickLine(x, y, x, y - 18 * u, 2 * u, c, 220);
	}

	// ---------- bloques ----------
	void DrawShade()
	{
		// degradado oscuro suave abajo para legibilidad
		int bands = 12; double hh = 230 * u;
		for (int i = 0; i < bands; i++)
		{
			int y0 = int(H - hh + i * hh / bands), y1 = int(H - hh + (i + 1) * hh / bands);
			Screen.Dim(0xFF05010C, 0.05 * i, 0, y0, W, y1 - y0);
		}
	}

	void DrawVitals()
	{
		int hp = CPlayer.health;
		int ar = GetArmorAmount();
		double x = 56 * u, base = H - 56 * u;
		bool low = hp <= 25;
		double pulse = low ? 0.55 + 0.45 * sin(Level.maptime * 12.0) : 1.0;
		Color hc = low ? PINK : CYAN;

		Bracket(x - 16 * u, base + 20 * u, 520, false, hc);
		Txt(fLab, fLabGlow, "VITALS", x, base - 205 * u, 0.62, DIMTXT, false, 0);
		Txt(fNum, fNumGlow, String.Format("%d", hp), x - 6 * u, base - 185 * u, 1.0, hc, false, 0.9 * pulse);
		double nx = x + fNum.StringWidth(String.Format("%d", max(hp, 100))) * u + 22 * u;
		Txt(fLab, fLabGlow, "HP", nx, base - 112 * u, 0.7, hc, false, 0.5);
		SegBar(x, base - 30 * u, 440 * u, 12 * u, hp / 100.0, hc);
		Txt(fLab, fLabGlow, String.Format("ARMOR  %d", ar), x, base - 8 * u, 0.62, ar > 0 ? MAGENTA : DIMTXT, false, ar > 0 ? 0.5 : 0);
		SegBar(x + 150 * u, base + 2 * u, 290 * u, 6 * u, ar / 200.0, MAGENTA, 16);
	}

	void DrawWeapon()
	{
		double x = W - 56 * u, base = H - 56 * u;
		Inventory a1, a2; int n1, n2;
		[a1, a2, n1, n2] = GetCurrentAmmo();
		String tag = CPlayer.ReadyWeapon ? CPlayer.ReadyWeapon.GetTag() : "";
		tag = tag.MakeUpper();

		Bracket(x + 16 * u, base + 20 * u, 520, true, MAGENTA);
		Txt(fLab, fLabGlow, tag, x, base - 205 * u, 0.62, DIMTXT, true, 0);
		String amt = a1 ? String.Format("%d", n1) : "--";
		Txt(fNum, fNumGlow, amt, x + 6 * u, base - 185 * u, 1.0, MAGENTA, true, 0.9);

		// reservas de munición
		static const Name ammoCls[] = { 'Clip', 'Shell', 'RocketAmmo', 'Cell' };
		static const String ammoLab[] = { "BUL", "SHL", "RKT", "CEL" };
		double cx = x;
		for (int i = 3; i >= 0; i--)
		{
			int amt1, mx; [amt1, mx] = GetAmount(ammoCls[i]);
			bool cur = a1 && a1.GetClassName() == ammoCls[i];
			String s = String.Format("%s %d", ammoLab[i], amt1);
			Color c = cur ? CYAN : (amt1 > 0 ? 0xFFB9C7E8 : 0xFF4A5570);
			Txt(fLab, fLabGlow, s, cx, base - 8 * u, 0.62, c, true, cur ? 0.6 : 0);
			if (cur) Box(cx - fLab.StringWidth(s) * 0.62 * u, base + 22 * u, fLab.StringWidth(s) * 0.62 * u, 3 * u, CYAN, 0.9);
			cx -= (fLab.StringWidth(s) * 0.62 + 34) * u;
		}
	}

	void DrawKeys()
	{
		static const Color kc[] = { 0xFFFF3355, 0xFF3D7BFF, 0xFFFFD23D };
		double x = 600 * u, y = H - 150 * u;
		for (int i = 0; i < 3; i++)
		{
			bool card = CPlayer.mo.CheckKeys(i + 1, false, true);
			bool skull = CPlayer.mo.CheckKeys(i + 4, false, true);
			if (!card && !skull) continue;
			Box(x - 4 * u, y - 4 * u, 30 * u, 30 * u, kc[i], 0.25);
			Box(x, y, 22 * u, 22 * u, kc[i], skull ? 0.5 : 1.0);
			y += 40 * u;
		}
	}

	void DrawCrosshair()
	{
		double cx = W / 2.0, cy = H / 2.0, g = 8 * u, l = 12 * u, t = 2 * u;
		Screen.DrawThickLine(cx - g - l, cy, cx - g, cy, t, CYAN, 200);
		Screen.DrawThickLine(cx + g, cy, cx + g + l, cy, t, CYAN, 200);
		Screen.DrawThickLine(cx, cy + g, cx, cy + g + l, t, CYAN, 200);
		Box(cx - 1.5 * u, cy - 1.5 * u, 3 * u, 3 * u, MAGENTA, 1.0);
	}
}
