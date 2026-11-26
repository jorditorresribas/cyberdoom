// CyberDoom — títulos de menú en Rajdhani con glow neón
class CyberMenuDelegate : DoomMenuDelegate
{
	override int DrawCaption(String title, Font fnt, int y, bool drawit)
	{
		Font f = Font.GetFont("cybermenu"), g = Font.GetFont("cybermenuglow");
		title = StringTable.Localize(title);
		double s = CleanXfac_1 * 1.5;
		double w = f.StringWidth(title) * s;
		double x = (Screen.GetWidth() - w) / 2, ty = 6 * CleanYfac_1;
		if (drawit)
		{
			Screen.DrawText(g, Font.CR_UNTRANSLATED, x, ty, title, DTA_ScaleX, s, DTA_ScaleY, s,
				DTA_FillColor, 0xFFFF2BD6, DTA_LegacyRenderStyle, STYLE_Add, DTA_Alpha, 0.9);
			Screen.DrawText(f, Font.CR_UNTRANSLATED, x, ty, title, DTA_ScaleX, s, DTA_ScaleY, s, DTA_FillColor, 0xFFFFE6FA);
			double ly = ty + f.GetHeight() * s * 0.92;
			Screen.DrawThickLine(x, ly, x + w, ly, max(1.0, CleanYfac_1 * 0.5), 0xFF22F0FF, 230);
		}
		return int(ty + f.GetHeight() * s + 6 * CleanYfac_1);
	}
}
