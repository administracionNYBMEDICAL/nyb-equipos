/** Contacto responsable del equipo dentro del cliente: nombre, teléfono (llamar) y mail. Solo para el personal. */
export function ContactInfo({ name, phone, email }: { name: string | null; phone: string | null; email: string | null }) {
  if (!name && !phone && !email) return <>—</>;
  const tel = phone?.replace(/[^\d+]/g, "");
  return (
    <span className="flex flex-wrap gap-x-3 gap-y-1">
      {name && <span className="font-medium">{name}</span>}
      {phone && (
        <a href={tel ? `tel:${tel}` : undefined} className="text-accent-strong underline">
          {phone}
        </a>
      )}
      {email && (
        <a href={`mailto:${email}`} className="break-all text-accent-strong underline">
          {email}
        </a>
      )}
    </span>
  );
}
