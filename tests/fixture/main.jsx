import React from 'react';
import { createRoot } from 'react-dom/client';
import { IonApp, IonContent, setupIonicReact } from '@ionic/react';
import '@ionic/react/css/core.css';

setupIonicReact();
createRoot(document.getElementById('root')).render(
  <IonApp>
    <IonContent>Docker smoke test</IonContent>
  </IonApp>,
);
