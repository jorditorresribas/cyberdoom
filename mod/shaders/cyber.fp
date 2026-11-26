// CyberDoom — gradación neón + bordes + glow + CRT
float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

vec3 fetch(vec2 uv) { return texture(InputTexture, clamp(uv, 0.0, 1.0)).rgb; }

void main()
{
	vec2 uv = TexCoord;
	vec2 px = 1.0 / vec2(textureSize(InputTexture, 0));
	vec2 d  = uv - 0.5;

	// Aberración cromática radial
	float ca = 0.0035 * dot(d, d);
	vec3 col;
	col.r = fetch(uv - d * ca).r;
	col.g = fetch(uv).g;
	col.b = fetch(uv + d * ca).b;

	// Nitidez (unsharp mask)
	vec3 blur = (fetch(uv + vec2(px.x, 0.0)) + fetch(uv - vec2(px.x, 0.0)) + fetch(uv + vec2(0.0, px.y)) + fetch(uv - vec2(0.0, px.y))) * 0.25;
	col += (col - blur) * 0.6;

	// Exposición: levantar sombras (Doom es muy oscuro)
	col = pow(col * 1.25, vec3(0.78));
	float L = luma(col);

	// Gradación: sombras índigo -> medios magenta -> altas luces cian
	vec3 cShadow = vec3(0.06, 0.14, 0.42);
	// Superficies cálidas (marrón, rojo) -> magenta; frías o grises (metal) -> cian
	float warm = smoothstep(-0.01, 0.10, col.r - col.b);
	vec3 cMid    = mix(vec3(0.10, 0.85, 0.95), vec3(1.00, 0.18, 0.75), warm);
	vec3 cHigh   = vec3(0.40, 1.00, 1.00);
	vec3 tint = (L < 0.40)
		? mix(cShadow, cMid, smoothstep(0.05, 0.40, L))
		: mix(cMid, mix(cHigh, vec3(1.0, 0.6, 0.95), warm * 0.5), smoothstep(0.40, 0.85, L));
	vec3 graded = tint * L * 1.7;

	// Conservar colores ya saturados (sangre, luces, items) y potenciarlos
	float sat = max(col.r, max(col.g, col.b)) - min(col.r, min(col.g, col.b));
	vec3 boosted = mix(vec3(L), col, 1.7) * 1.15;
	vec3 outc = mix(mix(col, graded, 0.55), boosted, smoothstep(0.18, 0.45, sat) * 0.7);

	if (quality >= 0.5)
	{
		// Bordes de neón: gradiente en cruz (4 lecturas)
		vec2 e = px * 2.0;
		float gx = luma(fetch(uv + vec2(e.x, 0.0))) - luma(fetch(uv - vec2(e.x, 0.0)));
		float gy = luma(fetch(uv + vec2(0.0, e.y))) - luma(fetch(uv - vec2(0.0, e.y)));
		float edge = smoothstep(0.11, 0.30, length(vec2(gx, gy)));
		vec3 neon = mix(vec3(0.0, 1.0, 1.0), vec3(1.0, 0.1, 0.85), 0.5 + 0.5 * sin(uv.y * 6.0 + timer * 0.8));
		outc += neon * edge * 0.35;
	}

	// Glow barato: recoger partes brillantes alrededor (taps según calidad)
	if (quality >= 1.5)
	{
		int taps = 12;
		float step_a = 6.2832 / float(taps);
		vec3 glow = vec3(0.0);
		for (int i = 0; i < taps; i++)
		{
			float a = float(i) * step_a;
			vec2 o = vec2(cos(a), sin(a));
			vec3 s1 = fetch(uv + o * px * 10.0);
			glow += s1 * max(luma(s1) - 0.55, 0.0);
			if (quality >= 1.5)
			{
				vec3 s2 = fetch(uv + o * px * 24.0);
				glow += 0.6 * s2 * max(luma(s2) - 0.55, 0.0);
			}
		}
		glow /= float(taps);
		outc += glow * vec3(1.1, 0.6, 1.4) * 2.2;
	}

	// Viñeta cinematográfica suave (sin scanlines ni grano: nada de CRT)
	float vig = smoothstep(1.05, 0.30, length(d * vec2(1.0, 1.15)));
	outc *= mix(0.72, 1.0, vig);

	// Curva S de contraste
	outc = clamp(outc, 0.0, 1.0);
	outc = mix(outc, outc * outc * (3.0 - 2.0 * outc), 0.6);
	FragColor = vec4(outc, 1.0);
}
