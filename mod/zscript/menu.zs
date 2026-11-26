// CyberDoom — elemento de menú neón: texto Rajdhani nítido a resolución real, con glow y barra de selección
class ListMenuItemCyberItem : ListMenuItemSelectable
{
	String mText;

	void Init(ListMenuDescriptor desc, String text, String hotkey, Name child, int param = 0)
	{
		Super.Init(desc.mXpos, desc.mYpos, desc.mLinespacing, child, param);
		mText = text;
		mHotkey = hotkey.GetNextCodePoint(0);
	}

	override void Draw(bool selected, ListMenuDescriptor desc)
	{
		Font f = Font.GetFont("cybermenu");
		Font g = Font.GetFont("cybermenuglow");
		double sx = CleanXfac, sy = CleanYfac;
		double cx = Screen.GetWidth() / 2.0, cy = Screen.GetHeight() / 2.0;
		double y = cy + (mYpos - 100) * sy;
		double w = f.StringWidth(mText) * sx;
		double x = cx + (mXpos - 160) * sx - w / 2;      // centrado
		Color cyan = 0xFF22F0FF, mag = 0xFFFF2BD6, dim = 0xFF9FB4D8;

		if (selected)
		{
			double pulse = 0.65 + 0.35 * sin(MSTime() * 0.25);
			double pad = 18 * sx, bh = f.GetHeight() * sy;
			// barra de selección translúcida + líneas neón
			Screen.Dim(0xFF2A0838, 0.55, int(x - pad), int(y + bh * 0.12), int(w + pad * 2), int(bh * 0.78));
			Screen.DrawThickLine(x - pad, y + bh * 0.90, x + w + pad, y + bh * 0.90, max(1.0, 0.6 * sy), cyan, 230);
			Screen.DrawThickLine(x - pad, y + bh * 0.12, x - pad, y + bh * 0.90, max(1.0, 0.6 * sy), mag, 255);
			Screen.DrawThickLine(x + w + pad, y + bh * 0.12, x + w + pad, y + bh * 0.90, max(1.0, 0.6 * sy), mag, 255);
			Screen.DrawText(g, Font.CR_UNTRANSLATED, x, y, mText, DTA_ScaleX, sx, DTA_ScaleY, sy,
				DTA_FillColor, mag, DTA_LegacyRenderStyle, STYLE_Add, DTA_Alpha, pulse);
			Screen.DrawText(f, Font.CR_UNTRANSLATED, x, y, mText, DTA_ScaleX, sx, DTA_ScaleY, sy, DTA_FillColor, 0xFFFFE6FA);
		}
		else
		{
			Screen.DrawText(g, Font.CR_UNTRANSLATED, x, y, mText, DTA_ScaleX, sx, DTA_ScaleY, sy,
				DTA_FillColor, cyan, DTA_LegacyRenderStyle, STYLE_Add, DTA_Alpha, 0.25);
			Screen.DrawText(f, Font.CR_UNTRANSLATED, x, y, mText, DTA_ScaleX, sx, DTA_ScaleY, sy, DTA_FillColor, dim);
		}
	}

	override int GetWidth()
	{
		return max(1, Font.GetFont("cybermenu").StringWidth(mText));
	}
}
