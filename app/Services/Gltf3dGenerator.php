<?php

namespace App\Services;

class Gltf3dGenerator
{
    /**
     * Generate a complete 3D glTF JSON string with embedded binary mesh and photo texture.
     *
     * @param string|null $imagePath Absolute path to dish photo file (JPEG/PNG)
     * @param string $shape Preset shape ('plate', 'burger', 'pizza', 'bowl', 'drink', 'cake')
     * @return string Valid glTF 2.0 JSON content
     */
    public static function generate(string $imagePath = null, string $shape = 'plate'): string
    {
        // 1. Prepare Base64 texture image
        $textureDataUri = self::prepareTextureDataUri($imagePath);

        // 2. Generate 3D Mesh Geometry (Vertices, Normals, UVs, Triangles)
        $geometry = self::buildShapeGeometry($shape);

        $vertices  = $geometry['vertices'];  // Array of [x, y, z]
        $normals   = $geometry['normals'];   // Array of [nx, ny, nz]
        $uvs       = $geometry['uvs'];       // Array of [u, v]
        $indices   = $geometry['indices'];   // Array of uint16 triangle vertex indices

        $vertexCount = count($vertices);
        $indexCount  = count($indices);

        // 3. Compute Min / Max bounds for POSITION accessor
        $minX = $minY = $minZ = INF;
        $maxX = $maxY = $maxZ = -INF;
        foreach ($vertices as $v) {
            $minX = min($minX, $v[0]);
            $maxX = max($maxX, $v[0]);
            $minY = min($minY, $v[1]);
            $maxY = max($maxY, $v[1]);
            $minZ = min($minZ, $v[2]);
            $maxZ = max($maxZ, $v[2]);
        }

        // 4. Pack Binary Buffers
        // Buffer 0: Indices (uint16 = 2 bytes)
        $indicesBinary = '';
        foreach ($indices as $idx) {
            $indicesBinary .= pack('v', $idx);
        }
        // Pad to 4-byte boundary
        $indicesLength = strlen($indicesBinary);
        if ($indicesLength % 4 !== 0) {
            $indicesBinary .= pack('v', 0);
            $indicesLength += 2;
        }

        // Buffer 1: Positions (3 x float32 = 12 bytes per vertex)
        $positionsBinary = '';
        foreach ($vertices as $v) {
            $positionsBinary .= pack('f3', $v[0], $v[1], $v[2]);
        }
        $positionsLength = strlen($positionsBinary);

        // Buffer 2: Normals (3 x float32 = 12 bytes per vertex)
        $normalsBinary = '';
        foreach ($normals as $n) {
            $normalsBinary .= pack('f3', $n[0], $n[1], $n[2]);
        }
        $normalsLength = strlen($normalsBinary);

        // Buffer 3: UVs (2 x float32 = 8 bytes per vertex)
        $uvsBinary = '';
        foreach ($uvs as $uv) {
            $uvsBinary .= pack('f2', $uv[0], $uv[1]);
        }
        $uvsLength = strlen($uvsBinary);

        // Combine into single binary buffer
        $fullBuffer = $indicesBinary . $positionsBinary . $normalsBinary . $uvsBinary;
        $totalBufferLength = strlen($fullBuffer);
        $base64Buffer = 'data:application/octet-stream;base64,' . base64_encode($fullBuffer);

        // Byte offsets inside fullBuffer
        $offsetIndices   = 0;
        $offsetPositions = $indicesLength;
        $offsetNormals   = $offsetPositions + $positionsLength;
        $offsetUvs       = $offsetNormals + $normalsLength;

        // 5. Construct glTF Structure
        $gltf = [
            'asset' => [
                'version' => '2.0',
                'generator' => 'DineDesk 3D AI Studio Engine',
            ],
            'scene' => 0,
            'scenes' => [
                ['nodes' => [0]],
            ],
            'nodes' => [
                [
                    'mesh' => 0,
                    'name' => 'Dish3DFoodItem',
                ],
            ],
            'meshes' => [
                [
                    'name' => 'FoodMesh',
                    'primitives' => [
                        [
                            'attributes' => [
                                'POSITION' => 1,
                                'NORMAL'   => 2,
                                'TEXCOORD_0' => 3,
                            ],
                            'indices'  => 0,
                            'material' => 0,
                        ],
                    ],
                ],
            ],
            'materials' => [
                [
                    'name' => 'DishFoodMaterial',
                    'pbrMetallicRoughness' => [
                        'baseColorTexture' => [
                            'index' => 0,
                        ],
                        'metallicFactor'  => 0.05,
                        'roughnessFactor' => 0.45,
                    ],
                    'doubleSided' => true,
                ],
            ],
            'textures' => [
                [
                    'sampler' => 0,
                    'source'  => 0,
                ],
            ],
            'samplers' => [
                [
                    'magFilter' => 9729,
                    'minFilter' => 9987,
                    'wrapS'     => 33071,
                    'wrapT'     => 33071,
                ],
            ],
            'images' => [
                [
                    'uri' => $textureDataUri,
                ],
            ],
            'accessors' => [
                // 0: INDICES
                [
                    'bufferView'    => 0,
                    'byteOffset'    => 0,
                    'componentType' => 5123, // UNSIGNED_SHORT
                    'count'         => $indexCount,
                    'type'          => 'SCALAR',
                    'min'           => [0],
                    'max'           => [max($indices)],
                ],
                // 1: POSITION
                [
                    'bufferView'    => 1,
                    'byteOffset'    => 0,
                    'componentType' => 5126, // FLOAT
                    'count'         => $vertexCount,
                    'type'          => 'VEC3',
                    'min'           => [$minX, $minY, $minZ],
                    'max'           => [$maxX, $maxY, $maxZ],
                ],
                // 2: NORMAL
                [
                    'bufferView'    => 2,
                    'byteOffset'    => 0,
                    'componentType' => 5126, // FLOAT
                    'count'         => $vertexCount,
                    'type'          => 'VEC3',
                    'min'           => [-1.0, -1.0, -1.0],
                    'max'           => [1.0, 1.0, 1.0],
                ],
                // 3: TEXCOORD_0
                [
                    'bufferView'    => 3,
                    'byteOffset'    => 0,
                    'componentType' => 5126, // FLOAT
                    'count'         => $vertexCount,
                    'type'          => 'VEC2',
                    'min'           => [0.0, 0.0],
                    'max'           => [1.0, 1.0],
                ],
            ],
            'bufferViews' => [
                // 0: INDICES
                [
                    'buffer'     => 0,
                    'byteOffset' => $offsetIndices,
                    'byteLength' => $indicesLength,
                    'target'     => 34963, // ELEMENT_ARRAY_BUFFER
                ],
                // 1: POSITION
                [
                    'buffer'     => 0,
                    'byteOffset' => $offsetPositions,
                    'byteLength' => $positionsLength,
                    'target'     => 34962, // ARRAY_BUFFER
                ],
                // 2: NORMAL
                [
                    'buffer'     => 0,
                    'byteOffset' => $offsetNormals,
                    'byteLength' => $normalsLength,
                    'target'     => 34962, // ARRAY_BUFFER
                ],
                // 3: TEXCOORD_0
                [
                    'buffer'     => 0,
                    'byteOffset' => $offsetUvs,
                    'byteLength' => $uvsLength,
                    'target'     => 34962, // ARRAY_BUFFER
                ],
            ],
            'buffers' => [
                [
                    'uri'        => $base64Buffer,
                    'byteLength' => $totalBufferLength,
                ],
            ],
        ];

        return json_encode($gltf, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
    }

    /**
     * Read image file and convert to Data URI (JPEG/PNG).
     */
    private static function prepareTextureDataUri(?string $imagePath): string
    {
        if ($imagePath && file_exists($imagePath)) {
            $mime = mime_content_type($imagePath) ?: 'image/jpeg';
            $content = file_get_contents($imagePath);
            if ($content && strlen($content) > 0) {
                return 'data:' . $mime . ';base64,' . base64_encode($content);
            }
        }

        // Fallback procedural SVG texture converted to data URI
        $fallbackSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
            <rect width="512" height="512" fill="#d97706"/>
            <circle cx="256" cy="256" r="200" fill="#f59e0b" stroke="#78350f" stroke-width="12"/>
            <text x="256" y="270" font-family="sans-serif" font-size="48" font-weight="bold" fill="#ffffff" text-anchor="middle">GOURMET DISH</text>
        </svg>';

        return 'data:image/svg+xml;base64,' . base64_encode($fallbackSvg);
    }

    /**
     * Build 3D mesh geometry data based on food shape preset.
     */
    private static function buildShapeGeometry(string $shape): array
    {
        $vertices = [];
        $normals  = [];
        $uvs      = [];
        $indices  = [];

        $segments = 32;

        switch (strtolower($shape)) {
            case 'burger':
            case 'sandwich':
                $radius = 0.55;
                $height = 0.35;
                // Dome top burger bun
                return self::generateCylinderWithDome($radius, $height, $segments, 0.12);

            case 'pizza':
            case 'flat':
                $radius = 0.85;
                $height = 0.06;
                // Flat disc pizza with raised crust rim
                return self::generatePizzaDisc($radius, $height, $segments);

            case 'bowl':
            case 'soup':
            case 'salad':
                $radius = 0.75;
                $height = 0.32;
                // Curved bowl with food level
                return self::generateBowl($radius, $height, $segments);

            case 'drink':
            case 'beverage':
            case 'cup':
                $radius = 0.35;
                $height = 0.50;
                // Glass / Cup cylinder with beverage surface
                return self::generateCylinderWithDome($radius, $height, $segments, 0.02);

            case 'cake':
            case 'dessert':
                $radius = 0.50;
                $height = 0.30;
                return self::generateCylinderWithDome($radius, $height, $segments, 0.04);

            case 'plate':
            default:
                $radius = 0.85;
                $height = 0.08;
                // Classic restaurant plate with center food surface
                return self::generatePlateDish($radius, $height, $segments);
        }
    }

    /**
     * Generate classic restaurant serving plate with dish food surface mapped to photo texture.
     */
    private static function generatePlateDish(float $radius, float $height, int $segments): array
    {
        $vertices = [];
        $normals  = [];
        $uvs      = [];
        $indices  = [];

        $foodRadius = $radius * 0.75;
        $foodY      = $height * 0.70;

        // --- 1. Top Food Surface (Center & Ring) ---
        // Center vertex
        $vertices[] = [0.0, $foodY, 0.0];
        $normals[]  = [0.0, 1.0, 0.0];
        $uvs[]      = [0.5, 0.5]; // Texture center

        // Outer food ring vertices
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $x = $foodRadius * $cos;
            $z = $foodRadius * $sin;

            $u = 0.5 + 0.5 * $cos;
            $v = 0.5 + 0.5 * $sin;

            $vertices[] = [$x, $foodY, $z];
            $normals[]  = [0.0, 1.0, 0.0];
            $uvs[]      = [$u, $v];
        }

        // Triangles for Top Food Surface
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = 0;
            $indices[] = 1 + $i;
            $indices[] = 1 + $next;
        }

        // --- 2. Plate Rim Ring (Raised ceramic edge) ---
        $rimStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $x = $radius * $cos;
            $z = $radius * $sin;

            // Map rim to outer edge of photo or border
            $u = 0.5 + 0.49 * $cos;
            $v = 0.5 + 0.49 * $sin;

            $vertices[] = [$x, $height, $z];
            $normals[]  = [0.2 * $cos, 0.95, 0.2 * $sin];
            $uvs[]      = [$u, $v];
        }

        // Quad triangles connecting Food Ring (1..N) to Rim Ring
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $f1 = 1 + $i;
            $f2 = 1 + $next;
            $r1 = $rimStartIndex + $i;
            $r2 = $rimStartIndex + $next;

            $indices[] = $f1;
            $indices[] = $r1;
            $indices[] = $f2;

            $indices[] = $f2;
            $indices[] = $r1;
            $indices[] = $r2;
        }

        // --- 3. Plate Outer Base (Bottom Shell) ---
        $bottomStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $x = $radius * 0.9 * $cos;
            $z = $radius * 0.9 * $sin;

            $vertices[] = [$x, 0.0, $z];
            $normals[]  = [0.0, -1.0, 0.0];
            $uvs[]      = [0.5, 0.5];
        }

        // Quad triangles connecting Rim to Bottom Base
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $r1 = $rimStartIndex + $i;
            $r2 = $rimStartIndex + $next;
            $b1 = $bottomStartIndex + $i;
            $b2 = $bottomStartIndex + $next;

            $indices[] = $r1;
            $indices[] = $b1;
            $indices[] = $r2;

            $indices[] = $r2;
            $indices[] = $b1;
            $indices[] = $b2;
        }

        // Bottom center cap
        $bottomCenterIndex = count($vertices);
        $vertices[] = [0.0, 0.0, 0.0];
        $normals[]  = [0.0, -1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = $bottomCenterIndex;
            $indices[] = $bottomStartIndex + $next;
            $indices[] = $bottomStartIndex + $i;
        }

        return [
            'vertices' => $vertices,
            'normals'  => $normals,
            'uvs'      => $uvs,
            'indices'  => $indices,
        ];
    }

    /**
     * Generate 3D Cylinder with Domed Top (Burger, Sandwich, Beverage, Cake).
     */
    private static function generateCylinderWithDome(float $radius, float $height, int $segments, float $domeHeight = 0.08): array
    {
        $vertices = [];
        $normals  = [];
        $uvs      = [];
        $indices  = [];

        // Top center dome vertex
        $topY = $height + $domeHeight;
        $vertices[] = [0.0, $topY, 0.0];
        $normals[]  = [0.0, 1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        // Top ring vertices
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.5 * $cos;
            $v = 0.5 + 0.5 * $sin;

            $vertices[] = [$radius * $cos, $height, $radius * $sin];
            $normals[]  = [0.3 * $cos, 0.9, 0.3 * $sin];
            $uvs[]      = [$u, $v];
        }

        // Top cap triangles
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = 0;
            $indices[] = 1 + $i;
            $indices[] = 1 + $next;
        }

        // Bottom ring vertices
        $bottomStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.5 * $cos;
            $v = 0.5 + 0.5 * $sin;

            $vertices[] = [$radius * $cos, 0.0, $radius * $sin];
            $normals[]  = [$cos, 0.0, $sin];
            $uvs[]      = [$u, $v];
        }

        // Side wall quads
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $t1 = 1 + $i;
            $t2 = 1 + $next;
            $b1 = $bottomStartIndex + $i;
            $b2 = $bottomStartIndex + $next;

            $indices[] = $t1;
            $indices[] = $b1;
            $indices[] = $t2;

            $indices[] = $t2;
            $indices[] = $b1;
            $indices[] = $b2;
        }

        // Bottom center vertex & cap
        $bottomCenterIndex = count($vertices);
        $vertices[] = [0.0, 0.0, 0.0];
        $normals[]  = [0.0, -1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = $bottomCenterIndex;
            $indices[] = $bottomStartIndex + $next;
            $indices[] = $bottomStartIndex + $i;
        }

        return [
            'vertices' => $vertices,
            'normals'  => $normals,
            'uvs'      => $uvs,
            'indices'  => $indices,
        ];
    }

    /**
     * Generate Pizza / Pie disc shape with crust rim.
     */
    private static function generatePizzaDisc(float $radius, float $height, int $segments): array
    {
        $vertices = [];
        $normals  = [];
        $uvs      = [];
        $indices  = [];

        // Pizza center
        $vertices[] = [0.0, $height, 0.0];
        $normals[]  = [0.0, 1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        $crustRadius = $radius * 1.08;
        $crustY      = $height * 1.8;

        // Inner pizza surface ring
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.45 * $cos;
            $v = 0.5 + 0.45 * $sin;

            $vertices[] = [$radius * $cos, $height, $radius * $sin];
            $normals[]  = [0.0, 1.0, 0.0];
            $uvs[]      = [$u, $v];
        }

        // Center to surface triangles
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = 0;
            $indices[] = 1 + $i;
            $indices[] = 1 + $next;
        }

        // Outer crust ring
        $crustStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.5 * $cos;
            $v = 0.5 + 0.5 * $sin;

            $vertices[] = [$crustRadius * $cos, $crustY, $crustRadius * $sin];
            $normals[]  = [0.4 * $cos, 0.8, 0.4 * $sin];
            $uvs[]      = [$u, $v];
        }

        // Connect surface to crust
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $s1 = 1 + $i;
            $s2 = 1 + $next;
            $c1 = $crustStartIndex + $i;
            $c2 = $crustStartIndex + $next;

            $indices[] = $s1;
            $indices[] = $c1;
            $indices[] = $s2;

            $indices[] = $s2;
            $indices[] = $c1;
            $indices[] = $c2;
        }

        // Bottom base
        $bottomStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $vertices[] = [$crustRadius * $cos, 0.0, $crustRadius * $sin];
            $normals[]  = [0.0, -1.0, 0.0];
            $uvs[]      = [0.5, 0.5];
        }

        // Connect crust to bottom
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $c1 = $crustStartIndex + $i;
            $c2 = $crustStartIndex + $next;
            $b1 = $bottomStartIndex + $i;
            $b2 = $bottomStartIndex + $next;

            $indices[] = $c1;
            $indices[] = $b1;
            $indices[] = $c2;

            $indices[] = $c2;
            $indices[] = $b1;
            $indices[] = $b2;
        }

        // Bottom center cap
        $bottomCenterIndex = count($vertices);
        $vertices[] = [0.0, 0.0, 0.0];
        $normals[]  = [0.0, -1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = $bottomCenterIndex;
            $indices[] = $bottomStartIndex + $next;
            $indices[] = $bottomStartIndex + $i;
        }

        return [
            'vertices' => $vertices,
            'normals'  => $normals,
            'uvs'      => $uvs,
            'indices'  => $indices,
        ];
    }

    /**
     * Generate Bowl shape with soup / food top surface.
     */
    private static function generateBowl(float $radius, float $height, int $segments): array
    {
        $vertices = [];
        $normals  = [];
        $uvs      = [];
        $indices  = [];

        $foodY      = $height * 0.75;
        $foodRadius = $radius * 0.82;

        // Inner food surface center
        $vertices[] = [0.0, $foodY, 0.0];
        $normals[]  = [0.0, 1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        // Inner food ring
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.5 * $cos;
            $v = 0.5 + 0.5 * $sin;

            $vertices[] = [$foodRadius * $cos, $foodY, $foodRadius * $sin];
            $normals[]  = [0.0, 1.0, 0.0];
            $uvs[]      = [$u, $v];
        }

        // Food center cap
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = 0;
            $indices[] = 1 + $i;
            $indices[] = 1 + $next;
        }

        // Outer bowl rim
        $rimStartIndex = count($vertices);
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $u = 0.5 + 0.49 * $cos;
            $v = 0.5 + 0.49 * $sin;

            $vertices[] = [$radius * $cos, $height, $radius * $sin];
            $normals[]  = [0.5 * $cos, 0.8, 0.5 * $sin];
            $uvs[]      = [$u, $v];
        }

        // Connect food ring to bowl rim
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $f1 = 1 + $i;
            $f2 = 1 + $next;
            $r1 = $rimStartIndex + $i;
            $r2 = $rimStartIndex + $next;

            $indices[] = $f1;
            $indices[] = $r1;
            $indices[] = $f2;

            $indices[] = $f2;
            $indices[] = $r1;
            $indices[] = $r2;
        }

        // Tapered bowl bottom ring
        $bottomStartIndex = count($vertices);
        $bottomRadius = $radius * 0.45;
        for ($i = 0; $i < $segments; $i++) {
            $theta = (2.0 * M_PI * $i) / $segments;
            $cos = cos($theta);
            $sin = sin($theta);

            $vertices[] = [$bottomRadius * $cos, 0.0, $bottomRadius * $sin];
            $normals[]  = [$cos, -0.2, $sin];
            $uvs[]      = [0.5, 0.5];
        }

        // Connect rim to bottom
        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;

            $r1 = $rimStartIndex + $i;
            $r2 = $rimStartIndex + $next;
            $b1 = $bottomStartIndex + $i;
            $b2 = $bottomStartIndex + $next;

            $indices[] = $r1;
            $indices[] = $b1;
            $indices[] = $r2;

            $indices[] = $r2;
            $indices[] = $b1;
            $indices[] = $b2;
        }

        // Bottom center cap
        $bottomCenterIndex = count($vertices);
        $vertices[] = [0.0, 0.0, 0.0];
        $normals[]  = [0.0, -1.0, 0.0];
        $uvs[]      = [0.5, 0.5];

        for ($i = 0; $i < $segments; $i++) {
            $next = ($i + 1) % $segments;
            $indices[] = $bottomCenterIndex;
            $indices[] = $bottomStartIndex + $next;
            $indices[] = $bottomStartIndex + $i;
        }

        return [
            'vertices' => $vertices,
            'normals'  => $normals,
            'uvs'      => $uvs,
            'indices'  => $indices,
        ];
    }
}
