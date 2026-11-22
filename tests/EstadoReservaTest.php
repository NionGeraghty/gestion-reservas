<?php
declare(strict_types=1);
namespace Tests;

use App\Modelo\EstadoReserva;
use PHPUnit\Framework\TestCase;

class EstadoReservaTest extends TestCase
{
    public function testPendientePuedeCambiar(): void
    {
        $this->assertTrue(EstadoReserva::Pendiente->puedeCambiar(EstadoReserva::Confirmada));
        $this->assertTrue(EstadoReserva::Pendiente->puedeCambiar(EstadoReserva::Cancelada));
    }
    public function testConfirmadaSoloCambiaACancelada(): void
    {
        $this->assertTrue(EstadoReserva::Confirmada->puedeCambiar(EstadoReserva::Cancelada));
        $this->assertFalse(EstadoReserva::Confirmada->puedeCambiar(EstadoReserva::Pendiente));
    }
    public function testCanceladaNoSeCambia(): void
    {
        $this->assertFalse(EstadoReserva::Cancelada->puedeCambiar(EstadoReserva::Pendiente));
        $this->assertFalse(EstadoReserva::Cancelada->puedeCambiar(EstadoReserva::Confirmada));
    }
}