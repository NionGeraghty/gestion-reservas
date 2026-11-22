<?php
declare(strict_types=1);
namespace Tests;

use App\Validacion\ReservaValidator;
use DateTimeImmutable;
use PHPUnit\Framework\TestCase;

class ReservaValidatorTest extends TestCase
{
    private function datosValidos(): array
    {
        return [
        'nombre_huesped' => 'Ana López',
        'email_huesped' => 'ana.lopez@example.com',
        'nombre_alojamiento' => 'Casa Rural El Robledal',
        'fecha_entrada' => (new DateTimeImmutable('+10 days'))->format('Y-m-d'),
        'fecha_salida' => (new DateTimeImmutable('+12 days'))->format('Y-m-d'),
        'importe' => '180.00',
        'notas' => 'Llegada tardía',
    ];
    }

    public function testDatosValidos(): void
    {
        $datos = $this->datosValidos();
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertEmpty($errores);
    }

    public function testNombreHuespedNoVacio(): void
    {
        $datos = $this->datosValidos();
        $datos['nombre_huesped'] = '';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('nombre_huesped', $errores);
    }

    public function testEmailHuespedNoVacio(): void
    {
        $datos = $this->datosValidos();
        $datos['email_huesped'] = '';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('email_huesped', $errores);
    }

    public function testEmailHuespedConFormatoValido(): void
    {
        $datos = $this->datosValidos();
        $datos['email_huesped'] = 'no-es-un-email';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('email_huesped', $errores);
    }

    public function testNombreAlojamientoNoVacio(): void
    {
        $datos = $this->datosValidos();
        $datos['nombre_alojamiento'] = '';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('nombre_alojamiento', $errores);
    }

    public function testImporteNoVacio(): void
    {
        $datos = $this->datosValidos();
        $datos['importe'] = '';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('importe', $errores);
    }

    public function testImporteNoTieneMasQueDosDecimales(): void
    {
        $datos = $this->datosValidos();
        $datos['importe'] = '180.555';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('importe', $errores);
    }

    public function testImporteNoPuedeSerNegativo(): void
    {
        $datos = $this->datosValidos();
        $datos['importe'] = '-5';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('importe', $errores);
    }

    public function testNotasNoSonNecesarias(): void
    {
        $datos = $this->datosValidos();
        $datos['notas'] = '';
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertEmpty($errores);
    }

    public function testFechaEntradaTieneQueEstarEnElFuturo(): void
    {
        $datos = $this->datosValidos();
        $datos['fecha_entrada'] = (new DateTimeImmutable('-10 days'))->format('Y-m-d');
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('fecha_entrada', $errores);
    }

    public function testFechaSalidaTieneQueEstarDespuesDeLaFechaEntrada(): void
    {
        $datos = $this->datosValidos();
        $datos['fecha_salida'] = (new DateTimeImmutable('+8 days'))->format('Y-m-d');
        $validator = new ReservaValidator();
        $errores = $validator->validarCreacion($datos);
        $this->assertArrayHasKey('fecha_salida', $errores);
    }
}