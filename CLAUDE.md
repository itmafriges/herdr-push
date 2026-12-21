# herdr-push

## updates.md: obligatorio y SIEMPRE con el autor

Todo cambio en un repo (código, documentación, configuración, despliegue) se apunta en el
`updates.md` de su raíz, en el mismo commit. Las entradas nuevas van arriba (si el archivo ya
sigue otro orden, respeta el suyo). Si el archivo no existe, se crea.

**Cada entrada dice quién ha hecho el cambio, con su nombre. Siempre, sin excepciones.**

- Ni git ni la sesión lo dicen: los commits salen como `itmafriges`, y la cuenta de Claude
  `it2@mafriges.com` la comparten Sergio y Albert.
- Si no lo sabes con certeza, **pregunta quién está al teclado antes de escribir la entrada**.
  No lo deduzcas del PC, del correo ni de las entradas anteriores.
- Si el cambio lo hace Claude por encargo de alguien, el autor es esa persona; el modelo va en
  su propia línea.

Formato de cada entrada:

```markdown
## AAAA-MM-DD HH:MM — Título breve
- Autor: <nombre de la persona>
- Modelo: <modelo> — effort: <nivel>   (desconocido si no se sabe; ninguno si no ha intervenido Claude)
- Rama: <rama>
- Qué se ha hecho: ...
- Archivos tocados: ...
- Pendiente: ...
```
