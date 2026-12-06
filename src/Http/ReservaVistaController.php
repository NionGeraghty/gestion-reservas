<?php
declare(strict_types=1);
namespace App\Http;

use App\Servicio\ReservaServicio;
use Twig\Environment;

class ReservaVistaController
{
    public function __construct(
        private ReservaServicio $servicio,
        private Environment $twig
    ){}

    public function listar(array $filtros): void
    {
        $reservas = $this->servicio->listar($filtros);
        echo $this->twig->render('reservas/lista.twig', ['reservas'=> $reservas, 'filtros'=> $filtros]);
    }

    public function obtener(string $id): void
    {
        $id = intval($id);
        $reserva = $this->servicio->obtener($id);
        echo $this->twig->render('reservas/detalle.twig', ['reserva'=> $reserva]);
    }
}