const formulario = document.querySelector('#filtros');
const tabla = document.querySelector('#tabla-reservas');
const plantillaFila = document.querySelector('#fila-reserva');
const plantillaVacia = document.querySelector('#fila-vacia');
const cajaErrores = document.querySelector('#errores-filtros');
const avisoCargando = document.querySelector('#cargando');
const botonFiltrar = formulario.querySelector('button[type="submit"]');

function formatearFecha(fecha) {
    return fecha.split('-').reverse().join('/');
}

function formatearImporte(importe) {
    const [entero, decimales] = Number(importe).toFixed(2).split('.');
    return entero.replace(/\B(?=(\d{3})+(?!\d))/g, '.') + ',' + decimales + ' €';
}

function pintarReservas(reservas) {
    tabla.replaceChildren();

    if (reservas.length === 0) {
        tabla.append(plantillaVacia.content.cloneNode(true));
        return;
    }

    for (const reserva of reservas) {
        const fila = plantillaFila.content.cloneNode(true);

        const enlace = fila.querySelector('[data-campo="enlace"]');
        enlace.href = '/reservas/' + reserva.id;
        enlace.textContent = reserva.nombre_huesped;

        fila.querySelector('[data-campo="nombre_alojamiento"]').textContent = reserva.nombre_alojamiento;
        fila.querySelector('[data-campo="fecha_entrada"]').textContent = formatearFecha(reserva.fecha_entrada);
        fila.querySelector('[data-campo="fecha_salida"]').textContent = formatearFecha(reserva.fecha_salida);

        const estado = fila.querySelector('[data-campo="estado"]');
        estado.textContent = reserva.estado;
        estado.className = 'estado estado-' + reserva.estado;

        fila.querySelector('[data-campo="importe"]').textContent = formatearImporte(reserva.importe);

        tabla.append(fila);
    }
}

function mostrarErrores(datos) {
    const mensajes = datos.campos ? Object.values(datos.campos) : [datos.error];

    const lista = document.createElement('ul');
    for (const mensaje of mensajes) {
        const elemento = document.createElement('li');
        elemento.textContent = mensaje;
        lista.append(elemento);
    }

    cajaErrores.replaceChildren(lista);
    cajaErrores.hidden = false;
}

function ocultarErrores() {
    cajaErrores.replaceChildren();
    cajaErrores.hidden = true;
}

formulario.addEventListener('submit', async (event) => {
    event.preventDefault();

    const params = new URLSearchParams(new FormData(formulario));
    avisoCargando.hidden = false;
    botonFiltrar.disabled = true;

    try {
        const respuesta = await fetch('/api/reservas?' + params);
        const datos = await respuesta.json();

        if (!respuesta.ok) {
            mostrarErrores(datos);
            return;
        }

        ocultarErrores();
        pintarReservas(datos);
        history.replaceState(null, '', '/reservas?' + params);
    } catch (error) {
        mostrarErrores({ error: 'No se ha podido conectar con el servidor.' });
    } finally {
        avisoCargando.hidden = true;
        botonFiltrar.disabled = false;
    }
});