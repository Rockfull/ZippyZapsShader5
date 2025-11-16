// 1. Uniforms obligatorios (Datos que vienen de JS)
uniform float u_time;
uniform vec2 u_resolution;

// 2. Función auxiliar 'tanh' (Tangente Hiperbólica)
// Muchos navegadores/drivers en WebGL 1 no la tienen nativa.
// Fórmula: (e^(2x) - 1) / (e^(2x) + 1)
vec2 my_tanh(vec2 x) {
    vec2 ex = exp(2.0 * clamp(x, -20.0, 20.0)); // Clamp evita infinitos
return (ex - 1.0) / (ex + 1.0);
}

void main() {
    // 3. Configuración de Coordenadas (Normalización)
    // Centramos el (0,0) en medio de la pantalla y corregimos el aspecto (aspect ratio)
    vec2 u = (gl_FragCoord.xy * 2.0 - u_resolution.xy) / u_resolution.y;
    
    // Escalamos un poco (el original multiplicaba por 0.2)
    u *= 0.2;

    // 'v' se usaba en el original como resolución, pero luego como variable temporal
    vec2 v = u_resolution.xy; 
    
    // 4. Inicialización de variables
    // 'o' acumulará el color. 'z' es una copia inicial.
    vec4 o = vec4(1.0, 2.0, 3.0, 0.0);
    vec4 z = o;

    // Variables del bucle
    float a = 0.5;          // Variable de acumulación de potencia
    float t = u_time;       // Tiempo local que irá cambiando en el bucle
    
    // 5. Bucle Principal (Iteraciones Fractales)
    // El original hacía "++i < 19.", iteramos 18 veces.
    for (float i = 1.0; i < 19.0; i++) {
        
        // --- PARTE A: Cálculo del denominador complejo ---
        // Esta fórmula distorsiona el espacio basándose en la posición y el tiempo.
        // Es la parte que crea las "ondas" y formas orgánicas.
        vec2 denominatorInput = 1.5 * u / (0.5 - dot(u, u)) - 9.0 * u.yx + t;
        
        // El término de longitud para dividir el color
        float len = length((1.0 + i * dot(v, v)) * sin(denominatorInput));
        
        // --- PARTE B: Acumulación de Color (o) ---
        // Sumamos luz basada en el coseno del tiempo y la iteración anterior
        o += (1.0 + cos(z + t)) / len;

        // --- PARTE C: Actualización de variables para la siguiente vuelta ---
        
        // Incrementamos el tiempo local y actualizamos 'a'
        t += 1.0;
        a += 0.03;

        // Actualizamos 'v' (vector de movimiento auxiliar)
        // pow(a, i) hace que el efecto cambie exponencialmente con cada iteración
        v = cos(t - 7.0 * u * pow(a, i)) - 5.0 * u;

        // --- PARTE D: Rotación y Distorsión de U ---
        
        // Matriz de rotación 2D basada en el índice 'i' y el tiempo
        // El vec4(0, 11, 33, 0) es un truco para obtener senos y cosenos desfasados
        float ang = i + 0.02 * t;
        mat2 rot = mat2(cos(ang), cos(ang - 11.0), 
                        cos(ang - 33.0), cos(ang));
        
        u *= rot; // Rotamos el espacio

        // Aplicamos la tangente hiperbólica (la distorsión "líquida")
        // Aquí reside gran parte de la estética del shader original
        vec2 tanhInput = 40.0 * dot(u, u) * cos(100.0 * u.yx + t);
        vec2 tanhTerm = my_tanh(tanhInput) / 200.0;

        // Término extra de coseno
        // exp(dot(o,o)) hace que el brillo afecte la distorsión
        float cosTermVal = 4.0 / exp(dot(o, o) / 100.0) + t;
        vec2 cosTerm = vec2(cos(cosTermVal) / 300.0);

        // Actualización final de la posición 'u' para la siguiente iteración
        u += tanhTerm + (0.2 * a * u) + cosTerm;
    }

    // 6. Mapeo de Color Final (Tone Mapping)
    // Convierte los valores acumulados (que pueden ser enormes) en colores visibles (0.0 - 1.0)
    // La fórmula original: 25.6 / (min(o, 13.) + 164. / o) - dot(u, u) / 250.
    
    vec4 finalColor = 25.6 / (min(o, 13.0) + 164.0 / o);
    
    // Restamos un viñeteado basado en la distancia
    finalColor -= dot(u, u) / 250.0;

    // Asignamos el alpha a 1.0 para que sea visible
    finalColor.w = 1.0;

    gl_FragColor = finalColor;
}