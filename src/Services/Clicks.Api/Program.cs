using System.Diagnostics;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.Use(async (context, next) =>
{
    var correlationId = Activity.Current?.TraceId.ToString() ?? Guid.NewGuid().ToString("N");
    context.Response.Headers["X-Correlation-Id"] = correlationId;
    await next(context);
});

app.MapGet("/health/live", () => Results.Ok(new { status = "live" }))
    .WithName("getLiveness");

// Readiness stays closed until the model and required data dependencies are available.
app.MapGet("/health/ready", (HttpContext context) =>
    {
        context.Response.Headers.RetryAfter = "30";
        return Results.Problem(
            statusCode: StatusCodes.Status503ServiceUnavailable,
            title: "Required service dependencies are unavailable.",
            type: "about:blank");
    })
    .WithName("getReadiness");

app.Run();

public partial class Program;
