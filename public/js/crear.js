const dialogo = document.querySelector('#dialogo-crear');
const formCrear = document.querySelector('#form-crear');
const errorGeneral = document.querySelector('#error-crear');
const botonGuardar = formCrear.querySelector('button[type="submit"]');

document.querySelector('#abrir-crear').addEventListener('click', () => {
    formCrear.reset();
    limpiarErrores();
    dialogo.showModal();
});

document.querySelector('#cerrar-crear').addEventListener('click', () => {
    dialogo.close();
});

function limpiarErrores() {
    for (const span of formCrear.querySelectorAll('[data-error-de]')) {
        span.textContent = '';
    }
    errorGeneral.textContent = '';
}

function mostrarErroresCampos(campos) {
    for (const [campo, mensaje] of Object.entries(campos)) {
        const span = formCrear.querySelector(`[data-error-de="${campo}"]`);
        if (span) {
            span.textContent = mensaje;
        } else {
            errorGeneral.textContent = mensaje;
        }
    }
}

function validarEnCliente(datos) {
    const errores = {};
    const hoy = new Date().toISOString().slice(0, 10);

    if (!datos.nombre_huesped?.trim()) {
        errores.nombre_huesped = 'El nombre es obligatorio';
    }

    if (!datos.email_huesped?.trim()) {
        errores.email_huesped = 'El correo electrónico es obligatorio';
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(datos.email_huesped.trim())) {
        errores.email_huesped = 'El correo electrónico no es válido';
    }

    if (!datos.nombre_alojamiento?.trim()) {
        errores.nombre_alojamiento = 'El alojamiento es obligatorio';
    }

    if (!datos.fecha_entrada) {
        errores.fecha_entrada = 'La fecha de entrada es obligatoria';
    } else if (datos.fecha_entrada < hoy) {
        errores.fecha_entrada = 'La fecha de entrada no puede estar en el pasado';
    }

    if (!datos.fecha_salida) {
        errores.fecha_salida = 'La fecha de salida es obligatoria';
    } else if (datos.fecha_entrada && datos.fecha_salida <= datos.fecha_entrada) {
        errores.fecha_salida = 'La fecha de salida tiene que ser después de la fecha de entrada';
    }

    if (!datos.importe) {
        errores.importe = 'El importe es obligatorio';
    } else if (!/^\d{1,8}(\.\d{1,2})?$/.test(datos.importe)) {
        errores.importe = 'El importe no es válido';
    }

    return errores;
}

formCrear.addEventListener('submit', async (event) => {
    event.preventDefault();
    limpiarErrores();

    const datos = Object.fromEntries(new FormData(formCrear));
    if (datos.notas === '') {
        delete datos.notas;
    }

    const erroresCliente = validarEnCliente(datos);
    if (Object.keys(erroresCliente).length > 0) {
        mostrarErroresCampos(erroresCliente);
        return;
    }

    botonGuardar.disabled = true;
    botonGuardar.textContent = 'Guardando…';

    try {
        const respuesta = await fetch('/api/reservas', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(datos),
        });
        const cuerpo = await respuesta.json();

        if (respuesta.status === 201) {
            window.location.href = '/reservas/' + cuerpo.id + '?creada=1';
            return;
        }

        if (cuerpo.campos) {
            mostrarErroresCampos(cuerpo.campos);
        } else {
            errorGeneral.textContent = cuerpo.error;
        }
    } catch (error) {
        errorGeneral.textContent = 'No se ha podido conectar con el servidor.';
    } finally {
        botonGuardar.disabled = false;
        botonGuardar.textContent = 'Guardar';
    }
});