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

formCrear.addEventListener('submit', async (event) => {
    event.preventDefault();
    limpiarErrores();

    const datos = Object.fromEntries(new FormData(formCrear));
    if (datos.notas === '') {
        delete datos.notas;
    }

    botonGuardar.disabled = true;

    try {
        const respuesta = await fetch('/api/reservas', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(datos),
        });
        const cuerpo = await respuesta.json();

        if (respuesta.status === 201) {
            window.location.href = '/reservas/' + cuerpo.id;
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
    }
});