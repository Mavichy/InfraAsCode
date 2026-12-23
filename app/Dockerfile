FROM golang:1.26-alpine AS builder

WORKDIR /app

COPY go.mod main.go ./

RUN CGO_ENABLED=0 go build -o server .

FROM scratch

WORKDIR /app

COPY --from=builder /app/server .
COPY index.html style.css background.png ./

EXPOSE 8080

CMD ["./server"]