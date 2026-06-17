# Práctica de Laboratorio 13 - Swift & SwiftUI

Este repositorio contiene dos proyectos desarrollados en iOS que demuestran mi progreso y aprendizaje en la construcción de aplicaciones modernas con SwiftUI, el patrón arquitectónico MVVM (Model-View-ViewModel) y el consumo de APIs web (REST) utilizando `URLSession`.

A lo largo de estos dos proyectos, se puede observar la evolución desde el uso tradicional de cierres (closures) hasta la adopción de la concurrencia moderna en Swift (`async` / `await`).

---

## 📁 Estructura Detallada del Proyecto

El repositorio está dividido en dos aplicaciones (carpetas) principales. Ambas consumen la API pública de prueba `https://jsonplaceholder.typicode.com/users`.

### 1. `pma-lab-13-fso` (Parte 1: Consumo Básico GET)
Esta carpeta contiene la primera versión de la aplicación. Su objetivo principal es aprender a hacer peticiones de red sencillas, decodificar el formato JSON e interactuar con la interfaz de usuario en tiempo real.

* **Arquitectura y Código:**
  * **Modelo (`User.swift`):** Estructura básica que adopta el protocolo `Codable` e `Identifiable` para mapear los campos `id` y `name` del JSON proporcionado por la API.
  * **ViewModel (`UserViewModel.swift`):** 
    * Se utiliza `URLSession.shared.dataTask(with: url)` junto con un "closure" para realizar la petición GET asíncrona.
    * Al recibir los datos, se decodifican usando `JSONDecoder()` y se actualiza la interfaz enviando los cambios al hilo principal con `DispatchQueue.main.async`.
    * Contiene una propiedad computada `filteredUsers` que reacciona en tiempo real a los cambios de un campo de búsqueda (`searchText`).
  * **Vista (`ContentView.swift`):** Presenta una interfaz limpia con una barra de búsqueda (`TextField`) y una `List` de SwiftUI que muestra los nombres de los usuarios, la cual invoca el método `fetchUsers()` mediante el modificador `.onAppear`.

### 2. `pma-lab13-fso-parte2` (Parte 2: Consumo Avanzado y CRUD)
En esta segunda fase, la aplicación se refactoriza y amplía significativamente para soportar no solo lectura, sino operaciones complejas de red creando un flujo de datos completo (Crear, Leer, Actualizar, Borrar).

* **Arquitectura y Código:**
  * **Modelo Extendido:** El modelo evoluciona para soportar atributos adicionales requeridos para la creación y edición (como el `email`), manteniéndose compatible con `Codable`.
  * **ViewModel Modernizado (`UserViewModel.swift`):**
    * **Migración a Async/Await:** Se abandonan los closures en favor de la concurrencia moderna de Swift. Se utiliza `try await URLSession.shared.data(from: url)` para tener un código lineal, manejando errores de forma más clara con `do-catch`.
    * **Operaciones CRUD Implementadas:**
      * **GET (`fetchUsers`):** Descarga la lista completa de usuarios.
      * **POST (`createUser`):** Configura un `URLRequest` enviando en el `httpBody` el JSON codificado con los nuevos datos (`name`, `email`). Al ser exitoso, añade el registro devuelto a la lista local.
      * **PUT (`updateUser`):** Actualiza un usuario existente dirigiéndose al endpoint `.../users/{id}` y actualizando el arreglo local para refrescar la UI inmediatamente.
      * **DELETE (`deleteUser`):** Llama al método HTTP DELETE para remover el usuario en la API y luego utiliza `.removeAll` en la lista local para reflejar el borrado.
    * **Uso de `@MainActor`:** Las actualizaciones de estado (`self.users = ...`) ya no dependen de `DispatchQueue`, sino que se envuelven de forma segura usando `await MainActor.run { ... }` garantizando que la UI se renderice correctamente en su hilo principal.

---

## 🚀 5 Conclusiones y Aprendizajes Clave

Al realizar este laboratorio, he podido reflexionar sobre mi curva de aprendizaje con Swift. Aquí están mis 5 conclusiones principales explicadas desde mi perspectiva como estudiante:

1. **El salto de Closures a Async/Await:** Descubrí que usar `async/await` (en la Parte 2) hace que el código sea infinitamente más fácil de entender. ¡Se lee de arriba hacia abajo, casi como una receta de cocina normal, en lugar de perderse en un laberinto de bloques de código anidados dentro de cierres!
2. **Haciendo cosas de verdad con CRUD:** Al principio (Parte 1) solo sabíamos "traer" datos de internet para verlos. En la Parte 2 aprendimos a configurar el `URLRequest` para usar POST, PUT y DELETE. Es muy emocionante ver cómo podemos crear cosas nuevas, modificarlas y borrarlas interactuando con un servidor real.
3. **El cuidado con el MainActor:** Me costó un poco, pero entendí que cuando descargamos datos estamos trabajando en un "segundo plano". Si queremos que esos datos aparezcan de golpe en la pantalla de la app, siempre tenemos que avisarle al hilo principal usando `MainActor.run`. Si nos olvidamos de esto, la aplicación se congela y colapsa.
4. **La magia de SwiftUI y @Published:** Me encanta que al poner la etiqueta `@Published` a mis variables (como la lista de usuarios o la barra de búsqueda), la pantalla se entera sola de que hubo un cambio y se redibuja de forma reactiva sin que yo tenga que programar cada pequeña actualización a mano.
5. **El orden y la paz del MVVM:** Separar nuestros archivos en "Modelos" (para los datos planos), "Vistas" (la interfaz visual) y "ViewModels" (el cerebro de las peticiones web) parecía hacer que escribiéramos más código al inicio, pero me salvó la vida porque ahora sé exactamente dónde buscar el código si algo en la red falla o si un diseño está mal.

---
*Este repositorio documenta mis pasos aprendiendo desarrollo móvil nativo con iOS y Swift.*
