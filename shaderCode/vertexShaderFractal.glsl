// Shader de vértices estándar para un plano 2D
void main() {
    // Proyección estándar de Three.js
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}