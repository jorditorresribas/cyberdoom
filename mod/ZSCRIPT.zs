version "4.14"
#include "zscript/hud.zs"
#include "zscript/menu.zs"
#include "zscript/delegate.zs"

// Tiñe la iluminación de cada sector con neón y añade niebla violeta.
class CyberHandler : EventHandler
{
	override void WorldLoaded(WorldEvent e)
	{
		CVar rc = CVar.FindCVar("cyber_reflect");
		int refl = rc ? rc.GetInt() : 1;
		for (int i = 0; i < level.sectors.Size(); i++)
		{
			Sector s = level.sectors[i];
			int l = s.lightlevel;
			Color c;
			if (l >= 192)
				c = (i % 3 == 0) ? Color(255, 255, 110, 235)   // magenta
				                 : Color(255, 110, 240, 255);  // cian
			else if (l >= 144)
				c = (i % 2 == 0) ? Color(255, 235, 160, 255)  // lila
				                 : Color(255, 140, 220, 255); // azul eléctrico
			else
				c = Color(255, 170, 190, 255);                // índigo
			s.SetColor(c);
			s.SetFade(Color(255, 45, 10, 80));
			// Suelo mojado: reflejo sutil (más en zonas iluminadas)
			if (refl >= 2) s.SetPlaneReflectivity(Sector.floor, l >= 160 ? 0.18 : 0.10);
			else if (refl == 1 && l >= 192) s.SetPlaneReflectivity(Sector.floor, 0.15);
		}
	}

	override void WorldTick()
	{
		PlayerInfo p = players[consoleplayer];
		CVar pp = CVar.GetCVar("cyber_pp", p);
		CVar q  = CVar.GetCVar("cyber_quality", p);
		Shader.SetEnabled(p, "cyber", pp ? pp.GetBool() : true);
		Shader.SetUniform1f(p, "cyber", "timer", level.maptime / 35.0);
		Shader.SetUniform1f(p, "cyber", "quality", q ? q.GetInt() : 2);
	}
}
