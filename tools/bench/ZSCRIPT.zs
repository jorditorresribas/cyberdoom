version "4.14"
// Mide fps medios durante 5 s (tras 3 s de carga) y los imprime en consola.
class CyberBench : EventHandler
{
	ui int bFrames; ui int bStart; ui bool bDone;
	override void RenderOverlay(RenderEvent e)
	{
		if (bDone || level.maptime < 105) return;
		int now = MSTime();
		if (bStart == 0) { bStart = now; bFrames = 0; return; }
		bFrames++;
		if (now - bStart >= 5000)
		{
			Console.Printf("BENCH fps=%.1f frames=%d", bFrames * 1000.0 / (now - bStart), bFrames);
			bDone = true;
		}
	}
}
