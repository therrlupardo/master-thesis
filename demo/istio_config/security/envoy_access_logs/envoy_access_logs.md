# Laboratorium - audyt

W ramach tego badania przedstawiona zostanie możliwość weryfikacji zdarzeń występujących w systemie.
W tym celu zostaną dodane specjalne logi do sidecar proxy, w których będzie zapisana informacja o operatorze 
żądania, które do nich trafiło.

W celu demostracji połączenia konieczna będzie inicjalizacja serwisów `sleep` oraz `httpbin`:
```bash
kubectl apply -f samples/sleep/sleep.yaml
kubectl apply -f samples/httpbin/httpbin.yaml
```

Następnie konieczne będzie uruchomienie odpowiedniej konfiguracji dla Envoy:
```bash
kubectl apply -f ./demo/istio_config/security/envoy_access_logs/envoy_telemetry.yaml
```

Następnym krokiem będzie wysłanie żądania z jednego serwisu do drugiego:
```bash
export SOURCE_POD=$(kubectl get pod -l app=sleep -o jsonpath={.items..metadata.name})
kubectl exec "$SOURCE_POD" -c sleep -- curl -sS -v httpbin:8000/status/418
```

Finalnie weryfikujemy logi zapisane w serwisach źródłowym i docelowym:
```bash
kubectl logs -l app=sleep -c istio-proxy
kubectl logs -l app=httpbin -c istio-proxy
```

Czyszczenie konfiguracji:
```bash
kubectl delete -f $ISTIO_LOCATION/samples/sleep/sleep.yaml
kubectl delete -f $ISTIO_LOCATION/samples/httpbin/httpbin.yaml
kubectl delete -f ./demo/istio_config/security/envoy_access_logs/envoy_telemetry.yaml
```