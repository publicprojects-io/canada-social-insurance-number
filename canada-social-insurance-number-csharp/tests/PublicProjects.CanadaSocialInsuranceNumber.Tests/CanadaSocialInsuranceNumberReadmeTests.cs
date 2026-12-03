// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class CanadaSocialInsuranceNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "046 454 286";
        if (CanadaSocialInsuranceNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(CanadaSocialInsuranceNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(CanadaSocialInsuranceNumberError error) => error switch
        {
                CanadaSocialInsuranceNumberError.Characters => "This number contains characters that are not allowed.",
                CanadaSocialInsuranceNumberError.Length => "This number has the wrong number of characters.",
                CanadaSocialInsuranceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                CanadaSocialInsuranceNumberError.Date => "The date of birth in this number is not a real date.",
                CanadaSocialInsuranceNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = CanadaSocialInsuranceNumber.Validate("\u00a746 454 286");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(CanadaSocialInsuranceNumber id) => $"stored {id.Value.Length} characters";

        var id = CanadaSocialInsuranceNumber.Parse("046 454 286");
        Assert.Equal("046454286", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("046454286", CanadaSocialInsuranceNumber.Compact("046 454 286"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["046 454 286", "\u00a746 454 286", ""];
        var accepted = inputs.Where(CanadaSocialInsuranceNumber.IsValid).ToArray();
        Assert.Equal(new[] { "046 454 286" }, accepted);

        var problems = inputs.Select(CanadaSocialInsuranceNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<CanadaSocialInsuranceNumberException>(() => CanadaSocialInsuranceNumber.Parse("\u00a746 454 286"));
        Assert.Equal(CanadaSocialInsuranceNumberError.Characters, thrown.Error);
        Assert.False(CanadaSocialInsuranceNumber.TryParse("\u00a746 454 286", out _));
    }
}
