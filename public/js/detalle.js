const acciones = document.querySelector('#acciones');
const idReserva = acciones.dataset.id;
const estadoTexto = document.querySelector('#estado-reserva');
const historial = document.querySelector('#historial');
const plantillaEvento = document.querySelector('#item-evento');
const errorAcciones = document.querySelector('#error-acciones');
const botones = acciones.querySelectorAll('button[data-estado]');
const mensajeAcciones = document.querySelector('#mensaje-acciones');

function formatearFechaHora(fechaHora) {
    const [fecha, hora] = fechaHora.split(' ');
    return fecha.split('-').reverse().join('/') + ' ' + hora.slice(0, 5);
}

function actualizarBotones(estado) {
    for (const boton of botones) {
        const destino = boton.dataset.estado;
        const permitido =
            (estado === 'pendiente') ||
            (estado === 'confirmada' && destino === 'cancelada');
        boton.hidden = !permitido;
    }
}

function pintarHistorial(eventos) {
    historial.replaceChildren();
    for (const evento of eventos) {
        const item = plantillaEvento.content.cloneNode(true);
        item.querySelector('li').textContent = formatearFechaHora(evento.fecha_creacion) + ': ' + evento.descripcion;
        historial.append(item);
    }
}

async function cambiarEstado(nuevoEstado) {
    errorAcciones.textContent = '';
    mensajeAcciones.textContent = 'Actualizando…';

    for (const boton of botones) {
        boton.disabled = true;
    }

    try {
        const respuesta = await fetch('/api/reservas/' + idReserva + '/estado', {
            method: 'PATCH',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ estado: nuevoEstado }),
        });
        const datos = await respuesta.json();

        if (!respuesta.ok) {
            errorAcciones.textContent = datos.error;
            mensajeAcciones.textContent = '';
            return;
        }

        estadoTexto.textContent = datos.estado;
        estadoTexto.className = 'estado estado-' + datos.estado;
        pintarHistorial(datos.eventos);
        actualizarBotones(datos.estado);
        mensajeAcciones.textContent = 'Reserva ' + datos.estado + ' correctamente.';
    } catch (error) {
        errorAcciones.textContent = 'No se ha podido conectar con el servidor.';
        mensajeAcciones.textContent = '';
    } finally {
        for (const boton of botones) {
            boton.disabled = false;
        }
    }
}

for (const boton of botones) {
    boton.addEventListener('click', () => {
        const destino = boton.dataset.estado;
        if (destino === 'cancelada' && !confirm('¿Seguro que quieres cancelar esta reserva?')) {
            return;
        }
        cambiarEstado(destino);
    });
}

const parametros = new URLSearchParams(location.search);
if (parametros.has('creada')) {
    mensajeAcciones.textContent = 'Reserva creada correctamente.';
    history.replaceState(null, '', location.pathname);
}